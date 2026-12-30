-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__lightning_main_2nd.lua
local H = ...
local abs = H.abs
local band = H.band
local bnot = H.bnot
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.ScaleAttr[4]
			r7 = A.RandomAttr[3]
			r8 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r11 = (r4 * 2.0)
			r12 = floor(r11)
			r11 = (r1 + D[2][4])
			r13 = (r12 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r17 = (r11 * r11)
			r18 = (r12 < 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = (r5 * 2.0)
			r19 = (r3 + (-0.11999999731779099))
			r20 = floor(r18)
			r18 = (r3 + (-0.15999999642372131))
			r21 = (r17 * 0)
			r17 = (0.0 - r12)
			r12 = (r14 + r17)
			r14 = fma(12.999999813735482, r19, 0.62000000476837158)
			r17 = fma(0, r19, 1)
			r19 = fma(0.15217402430923563, r18, 1.1399999856948853)
			r22 = fma(0, r18, 1)
			r18 = (r21 * 0.5)
			r23 = (r18 * (-1))
			r18 = (r21 * 0.5)
			r24 = (r18 * 0)
			r18 = (r21 * 0.5)
			r21 = (r18 * 0)
			r18 = fma(r11, r8, r21)
			r8 = (r7 * 2.0)
			r21 = fma(r11, r9, r23)
			r23 = fma(r11, r10, r24)
			r10 = floor(r8)
			r8 = (r3 >= 0.11999999731779099)
			r11 = (r8 and 1.0 or 0.0)
			r8 = fma(r18, r2, r13)
			r13 = fma(r21, r2, r15)
			r21 = (r3 >= 0.15999999642372131)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (r5 + r7)
			r18 = fma(r11, (-0.62000000476837158), 0.62000000476837158)
			r24 = (r8 * D[4][1])
			r9 = (r20 > 0.0)
			r25 = (r9 and 1.0 or 0.0)
			r9 = (r20 < 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = fma(r11, (-1), 1)
			r26 = (r10 > 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r13, D[4][2], r24)
			r24 = (r10 < 0.0)
			r10 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r15)
			r28 = fma(r11, r24, r11)
			r11 = fma(r23, r2, r16)
			r2 = (0.0 - r20)
			r20 = (r25 + r2)
			r2 = (0.0 - r10)
			r10 = (r27 + r2)
			r27 = fma(r17, r28, r9)
			r9 = fma(r14, r28, r18)
			r18 = fma(r11, D[4][3], r26)
			r26 = (r8 * D[6][1])
			r14 = (r20 * 1)
			r20 = (r4 + r7)
			K[8] = (r18 + D[4][4])
			r18 = fma(r13, D[6][2], r26)
			r26 = (r4 + r5)
			r28 = (r1 * 0.014355279354681791)
			r1 = fma(r21, 0.5, (-0.5))
			r21 = fma(r20, 0.5, (-0.5))
			r20 = (0.0 - K[8])
			r17 = (r20 + W[17][1])
			r20 = fma(r11, D[6][3], r18)
			r18 = (r3 >= 0.62000000476837158)
			r3 = (r18 and 1.0 or 0.0)
			r18 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r23 = r2
			r16 = abs(r17)
			r24 = (r16 == 0.0)
			r16 = exp2(r28)
			K[15] = (r20 + D[6][4])
			r20 = (r1 * 0)
			r1 = fma(r26, 0.5, (-0.5))
			r26 = (0.0 - r3)
			r28 = fma(r15, r26, r15)
			r15 = (r21 * 0)
			r21 = (0.0 - K[15])
			r26 = (r21 + W[17][3])
			r21 = (r10 * 0)
			r10 = (r1 * 0)
			r1 = fma(r19, r28, r9)
			r9 = fma(r22, r28, r27)
			r22 = fma(r20, 2.0, 0)
			r20 = fma(r16, 100.00009536752259, (-100.00009536752259))
			r16 = abs(r26)
			r27 = (r16 == 0.0)
			r16 = (r27 and r24)
			r27 = fma(r15, 2.0, 0)
			r15 = (r12 * 0)
			r12 = fma(r10, 2.0, 0)
			r10 = fma(r3, 1.2100000381469727, r1)
			r1 = (r8 * D[5][1])
			r8 = A.ScaleAttr[2]
			r28 = fma(r3, 1, r9)
			r3 = (r22 * r21)
			r9 = (r21 * r2)
			r21 = (r27 * r15)
			r19 = f2i(r3)
			r29 = ((r16 and tobit(-1) or 0))
			r30 = (r12 * r14)
			r31 = (r15 * r25)
			r15 = (r14 * r18)
			r14 = r20
			if r16 then
				r32 = (0.0 - K[15])
				r33 = (0.0 - W[17][3])
				r34 = (r32 < r33)
				r33 = ((r34 and tobit(-1) or 0))
			else
				r33 = 0
			end
			r34 = fma(r13, D[5][2], r1)
			r13 = fma(r9, (-2.0), r2)
			r9 = fma(r21, (-2.0), r27)
			r27 = fma(r31, (-2.0), r25)
			r31 = fma(r15, (-2.0), r18)
			r18 = (r4 + (-0.5))
			r4 = fma(r11, D[5][3], r34)
			r11 = (0.0 - K[8])
			r34 = (0.0 - W[17][1])
			r15 = (r11 > r34)
			r11 = (r15 and r16)
			r15 = (r6 * r10)
			r10 = abs(r26)
			r6 = (r10 == 0.0)
			r10 = (((r6 and tobit(-1) or 0)) == 0)
			r34 = (((r6 and tobit(-1) or 0)) < 0)
			r6 = (r5 + (-0.5))
			r5 = fma(r18, 0, r31)
			r31 = (r7 + (-0.5))
			if r16 then
				r7 = bnot(r33)
				r33 = (((r7 ~= 0)) and 0.0 or 3.1415927410125732)
				r23 = r33
			end
			K[17] = (r4 + D[5][4])
			r4 = (0.0 - W[17][1])
			r33 = (K[8] + r4)
			r4 = fma(r3, (-2.0), r22)
			r3 = fma(r30, (-2.0), r12)
			r12 = fma(r6, 0, r13)
			r6 = f2i(r23)
			if r16 then
				r16 = (0.0 - r23)
				r23 = (r16 + (-0.0))
				r19 = f2i(r23)
			end
			r23 = fma(r31, 0, r27)
			r31 = (0.0 - W[17][2])
			r27 = (K[17] + r31)
			r31 = (r33 * r33)
			r33 = (r28 * r8)
			r28 = fma(r3, r20, r5)
			if r11 then
				r6 = r19
			end
			r19 = fma(r4, r20, r12)
			r12 = fma(r9, r20, r23)
			r20 = fma(r27, r27, r31)
			r31 = (not r10)
			r10 = (r34 or r31)
			r31 = (r24 and r10)
			r10 = r6
			r24 = i2f(r6)
			if (not r31) then
				r31 = abs(r17)
				r6 = (r31 == i2f(2139095040))
				r31 = abs(r26)
				r34 = (r31 == i2f(2139095040))
				r31 = (((r34 and tobit(-1) or 0)) == 0)
				r27 = (((r34 and tobit(-1) or 0)) < 0)
				r34 = abs(r26)
				r23 = (r34 == i2f(2139095040))
				r34 = (r23 and r6)
				if r34 then
					r23 = (0.0 - K[15])
					r9 = (0.0 - W[17][3])
					r4 = (r23 < r9)
					r29 = ((r4 and tobit(-1) or 0))
				end
				if r34 then
					r10 = 1061752795
				end
				r4 = (0.0 - K[8])
				r9 = (0.0 - W[17][1])
				r23 = (r4 > r9)
				r4 = (r23 and r34)
				r23 = i2f(r10)
				if r34 then
					r9 = bnot(r29)
					r29 = (((r9 ~= 0)) and i2f(r10) or 2.356194496154785)
					r23 = r29
				end
				r29 = r23
				if r34 then
					r34 = (0.0 - r23)
					r23 = (r34 + (-0.0))
					r14 = r23
				end
				if r4 then
					r29 = r14
				end
				r14 = (not r31)
				r31 = (r27 or r14)
				r27 = (r6 and r31)
				r24 = r29
				if (not r27) then
					r27 = abs(r17)
					r29 = abs(r26)
					r6 = mx(r27, r29)
					r27 = abs(r17)
					r29 = abs(r26)
					r31 = mn(r27, r29)
					r29 = (0.0 - K[15])
					r27 = (0.0 - W[17][3])
					r14 = (r29 < r27)
					r29 = (r6 >= 16.0)
					r27 = r6
					r4 = r31
					if r29 then
						r23 = (r6 * 0.0625)
						r27 = r23
					end
					if r29 then
						r29 = (r31 * 0.0625)
						r4 = r29
					end
					r29 = (1.0 / r27)
					r27 = abs(r17)
					r17 = abs(r26)
					r26 = (r27 > r17)
					r17 = (r29 * r4)
					r4 = (r17 * r17)
					r29 = (r4 + 11.3353882)
					r27 = fma(r4, (-0.8233629465103149), (-5.67486715))
					r31 = fma(r4, r29, 28.84246826171875)
					r29 = fma(r4, r27, (-6.565555095672607))
					r27 = fma(r4, r31, 19.696670532226562)
					r31 = (r4 * r29)
					r29 = (1.0 / r27)
					r27 = (r17 * r31)
					r31 = fma(r27, r29, r17)
					r29 = r31
					if r26 then
						r26 = (0.0 - r31)
						r31 = (r26 + 1.57079637)
						r29 = r31
					end
					r31 = (0.0 - K[8])
					r26 = (0.0 - W[17][1])
					r17 = (r31 > r26)
					r26 = r29
					if r14 then
						r14 = (0.0 - r29)
						r29 = (r14 + 3.14159274)
						r26 = r29
					end
					r24 = r26
					if r17 then
						r17 = (0.0 - r26)
						r26 = (r17 + (-0.0))
						r24 = r26
					end
				end
			end
			r26 = (0.0 - r24)
			r24 = (r19 + r26)
			K[10] = (r15 * D[3][2])
			r15 = cos(r28)
			r19 = sin(r28)
			r28 = (0.0 - W[17][3])
			r26 = (K[15] + r28)
			r28 = cos(r12)
			r17 = sin(r12)
			r12 = sin(r24)
			r29 = cos(r24)
			K[7] = (r33 * D[3][3])
			r33 = fma(r26, r26, r20)
			r20 = sqrt(r33)
			K[12] = (r15 * r28)
			r33 = (r15 * r12)
			r26 = (r19 * r12)
			r12 = (r15 * r29)
			K[16] = (0.0 - r17)
			K[14] = (r28 * r29)
			K[13] = (r19 * r28)
			r28 = (r19 * r29)
			K[18] = fma(r17, r12, r26)
			r12 = mn(r20, 5)
			r20 = (0.0 - r33)
			K[9] = fma(r17, r28, r20)
			K[11] = (r12 * 0.20000000000000001)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 1, r9)
			r9 = (K[10] * r5)
			r5 = (K[7] * r8)
			r8 = (r5 * K[16])
			r7 = (r5 * K[12])
			r6 = fma(r9, K[14], r8)
			r8 = (r5 * K[13])
			r5 = fma(r9, K[18], r7)
			r7 = (0.0 + r6)
			r6 = fma(r9, K[9], r8)
			r8 = (0.0 + r5)
			r5 = fma(K[11], r7, K[8])
			r7 = (0.0 + r6)
			r6 = fma(K[11], r8, K[17])
			r8 = (r5 * W[11][1])
			r9 = (r5 * W[10][1])
			r10 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = fma(K[11], r7, K[15])
			r7 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[10][2], r9)
			r9 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[8][2], r11)
			r11 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[10][3], r8)
			r8 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r7 + W[10][4])
			r7 = (r8 + W[9][4])
			r8 = (r9 + W[8][4])
			r2 = r8
			r4 = r7
			r1 = r11
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

