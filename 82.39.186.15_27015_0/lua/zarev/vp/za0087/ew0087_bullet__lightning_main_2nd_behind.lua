-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__lightning_main_2nd_behind.lua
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
			r2 = A.RandomAttr[3]
			r7 = A.ScaleAttr[4]
			r8 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r11 = (r4 * 2.0)
			r12 = floor(r11)
			r11 = (r1 + D[2][4])
			r13 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r16 = (r11 * r11)
			r17 = (r5 * 2.0)
			r18 = floor(r17)
			r17 = (r12 < 0.0)
			r19 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.11999999731779099))
			r20 = (r12 > 0.0)
			r12 = (r20 and 1.0 or 0.0)
			r20 = (r16 * 0)
			r16 = (r3 + (-0.15999999642372131))
			r21 = (0.0 - r19)
			r19 = (r21 + r12)
			r21 = (r2 * 2.0)
			r12 = (r20 * 0.5)
			r22 = (r12 * 0)
			r12 = (r20 * 0.5)
			r23 = (r12 * (-1))
			r12 = (r20 * 0.5)
			r20 = (r12 * 0)
			r12 = fma(r11, r8, r22)
			r8 = floor(r21)
			r21 = fma(r11, r9, r23)
			r9 = fma(r11, r10, r20)
			r10 = fma(0, r16, 1)
			r11 = fma(12.999999813735482, r17, 0.62000000476837158)
			r20 = fma(0, r17, 1)
			r17 = fma(r12, r7, r13)
			r13 = fma(r21, r7, r14)
			r21 = fma(0.15217402430923563, r16, 1.1399999856948853)
			r16 = (r18 < 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (r4 + r5)
			r12 = (r18 > 0.0)
			r18 = (r12 and 1.0 or 0.0)
			r12 = (r17 * D[4][1])
			r23 = fma(r9, r7, r15)
			r7 = (r3 >= 0.11999999731779099)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 0.15999999642372131)
			r15 = (r7 and 1.0 or 0.0)
			r7 = fma(r13, D[4][2], r12)
			r12 = (r8 < 0.0)
			r22 = (r12 and 1.0 or 0.0)
			r12 = (r17 * D[6][1])
			r24 = (r8 > 0.0)
			r8 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r14)
			r14 = (r24 + r18)
			r18 = fma(r23, D[4][3], r7)
			r7 = fma(r9, (-0.62000000476837158), 0.62000000476837158)
			r24 = fma(r9, (-1), 1)
			r25 = (0.0 - r15)
			r26 = fma(r9, r25, r9)
			r25 = (0.0 - r22)
			r22 = (r25 + r8)
			r8 = fma(r13, D[6][2], r12)
			K[11] = (r18 + D[4][4])
			r18 = fma(r11, r26, r7)
			r11 = fma(r20, r26, r24)
			r26 = fma(r23, D[6][3], r8)
			r8 = (0.0 - K[11])
			r24 = (r8 + W[17][1])
			r8 = (r1 * 0.014355279354681791)
			r1 = (r5 + r2)
			r20 = fma(r16, 0.5, (-0.5))
			r16 = (r3 >= 0.62000000476837158)
			r3 = (r16 and 1.0 or 0.0)
			K[17] = (r26 + D[6][4])
			r26 = abs(r24)
			r16 = (r26 == 0.0)
			r26 = (r4 + r2)
			r7 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r9 = fma(r1, 0.5, (-0.5))
			r1 = exp2(r8)
			r8 = (0.0 - K[17])
			r27 = (r8 + W[17][3])
			r8 = r7
			r28 = (r20 * 0)
			r20 = (0.0 - r3)
			r29 = fma(r15, r20, r15)
			r20 = fma(r26, 0.5, (-0.5))
			r26 = (r9 * 0)
			r9 = (r14 * 1)
			r14 = fma(r28, 2.0, 0)
			r28 = abs(r27)
			r15 = (r28 == 0.0)
			r28 = (r15 and r16)
			r15 = fma(r21, r29, r18)
			r21 = fma(r10, r29, r11)
			r11 = A.ScaleAttr[2]
			r29 = fma(r26, 2.0, 0)
			r26 = f2i(r15)
			r10 = ((r28 and tobit(-1) or 0))
			r18 = fma(r1, 100.00009536752259, (-100.00009536752259))
			r1 = (r22 * 0)
			r22 = (r19 * 0)
			r19 = (r20 * 0)
			r20 = (r14 * r9)
			r30 = fma(r3, 1.2100000381469727, r15)
			r15 = fma(r3, 1, r21)
			r21 = (r29 * r1)
			r3 = abs(r27)
			r31 = (r3 == 0.0)
			r3 = (((r31 and tobit(-1) or 0)) == 0)
			r32 = (((r31 and tobit(-1) or 0)) < 0)
			r31 = (r9 * r7)
			if r28 then
				r9 = (0.0 - K[17])
				r33 = (0.0 - W[17][3])
				r34 = (r9 < r33)
				r9 = ((r34 and tobit(-1) or 0))
			else
				r9 = 0
			end
			r34 = (r22 * r25)
			r33 = fma(r19, 2.0, 0)
			r19 = (r1 * r12)
			r1 = fma(r20, (-2.0), r14)
			r14 = fma(r31, (-2.0), r7)
			r31 = (0.0 - K[11])
			r7 = (0.0 - W[17][1])
			r20 = (r31 > r7)
			r31 = (r20 and r28)
			r20 = fma(r21, (-2.0), r29)
			r21 = fma(r34, (-2.0), r25)
			r34 = fma(r19, (-2.0), r12)
			r19 = (r33 * r22)
			r22 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = r4
			if r28 then
				r12 = bnot(r9)
				r9 = (((r12 ~= 0)) and 0.0 or 3.1415927410125732)
				r8 = r9
			end
			r9 = (r6 * r30)
			r6 = fma(r19, (-2.0), r33)
			r19 = fma(r22, 0, r14)
			r22 = fma(r4, 0, r34)
			r4 = fma(r5, 0, r21)
			r5 = f2i(r8)
			if r28 then
				r28 = (0.0 - r8)
				r8 = (r28 + (-0.0))
				r26 = f2i(r8)
			end
			r8 = (r15 * r11)
			r15 = fma(r1, r18, r19)
			r19 = fma(r20, r18, r22)
			r22 = fma(r6, r18, r4)
			if r31 then
				r5 = r26
			end
			r26 = (not r3)
			r3 = (r32 or r26)
			r32 = (r16 and r3)
			r3 = r5
			r16 = i2f(r5)
			if (not r32) then
				r32 = abs(r24)
				r5 = (r32 == i2f(2139095040))
				r32 = abs(r27)
				r26 = (r32 == i2f(2139095040))
				r32 = (((r26 and tobit(-1) or 0)) == 0)
				r31 = (((r26 and tobit(-1) or 0)) < 0)
				r26 = abs(r27)
				r18 = (r26 == i2f(2139095040))
				r26 = (r18 and r5)
				if r26 then
					r18 = (0.0 - K[17])
					r6 = (0.0 - W[17][3])
					r4 = (r18 < r6)
					r10 = ((r4 and tobit(-1) or 0))
				end
				if r26 then
					r3 = 1061752795
				end
				r4 = (0.0 - K[11])
				r18 = (0.0 - W[17][1])
				r6 = (r4 > r18)
				r18 = (r6 and r26)
				r6 = i2f(r3)
				if r26 then
					r4 = bnot(r10)
					r10 = (((r4 ~= 0)) and i2f(r3) or 2.356194496154785)
					r6 = r10
				end
				r10 = r6
				if r26 then
					r26 = (0.0 - r6)
					r6 = (r26 + (-0.0))
					r2 = r6
				end
				if r18 then
					r10 = r2
				end
				r2 = (not r32)
				r32 = (r31 or r2)
				r31 = (r5 and r32)
				r16 = r10
				if (not r31) then
					r31 = abs(r27)
					r10 = abs(r24)
					r5 = mx(r31, r10)
					r31 = abs(r27)
					r10 = abs(r24)
					r32 = mn(r31, r10)
					r31 = (0.0 - K[17])
					r10 = (0.0 - W[17][3])
					r2 = (r31 < r10)
					r31 = (r5 >= 16.0)
					r10 = r5
					r18 = r32
					if r31 then
						r6 = (r5 * 0.0625)
						r10 = r6
					end
					if r31 then
						r31 = (r32 * 0.0625)
						r18 = r31
					end
					r31 = (1.0 / r10)
					r10 = abs(r24)
					r24 = abs(r27)
					r27 = (r10 > r24)
					r10 = (r31 * r18)
					r18 = (r10 * r10)
					r31 = (r18 + 11.3353882)
					r24 = fma(r18, (-0.8233629465103149), (-5.67486715))
					r32 = fma(r18, r31, 28.84246826171875)
					r31 = fma(r18, r24, (-6.565555095672607))
					r24 = fma(r18, r32, 19.696670532226562)
					r32 = (r18 * r31)
					r18 = (1.0 / r24)
					r24 = (r10 * r32)
					r32 = fma(r18, r24, r10)
					r10 = r32
					if r27 then
						r27 = (0.0 - r32)
						r32 = (r27 + 1.57079637)
						r10 = r32
					end
					r32 = (0.0 - K[11])
					r27 = (0.0 - W[17][1])
					r18 = (r32 > r27)
					r27 = r10
					if r2 then
						r2 = (0.0 - r10)
						r10 = (r2 + 3.14159274)
						r27 = r10
					end
					r16 = r27
					if r18 then
						r18 = (0.0 - r27)
						r27 = (r18 + (-0.0))
						r16 = r27
					end
				end
			end
			r27 = (0.0 - r16)
			r16 = (r19 + r27)
			K[9] = (r9 * D[3][2])
			r9 = cos(r15)
			r19 = sin(r15)
			r15 = cos(r22)
			r27 = sin(r22)
			r22 = sin(r16)
			K[15] = (r8 * D[3][3])
			r8 = cos(r16)
			r16 = (r17 * D[5][1])
			r17 = fma(r13, D[5][2], r16)
			r13 = (r9 * r22)
			r16 = (r9 * r8)
			r18 = (r19 * r22)
			K[14] = (r15 * r9)
			K[13] = (0.0 - r27)
			K[8] = (r15 * r8)
			K[7] = (r15 * r19)
			r15 = (r19 * r8)
			K[16] = fma(r27, r16, r18)
			r18 = fma(r23, D[5][3], r17)
			r17 = (0.0 - r13)
			K[12] = fma(r27, r15, r17)
			K[10] = (r18 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r9 = (K[9] * r5)
			r5 = (K[15] * r8)
			r8 = (r5 * K[13])
			r7 = (r5 * K[14])
			r6 = fma(r9, K[8], r8)
			r8 = (r5 * K[7])
			r5 = fma(r9, K[16], r7)
			r7 = (K[11] + r6)
			r6 = fma(r9, K[12], r8)
			r9 = (K[10] + r5)
			r5 = (0.0 + r7)
			r7 = (K[17] + r6)
			r6 = (0.0 + r9)
			r9 = (r5 * W[0][1])
			r8 = (r5 * W[1][1])
			r10 = (0.0 + r7)
			r7 = (r5 * W[2][1])
			r11 = (r5 * W[9][1])
			r12 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r8)
			r8 = (r5 * W[3][1])
			r13 = fma(r6, W[2][2], r7)
			r7 = fma(r6, W[9][2], r11)
			r11 = fma(r10, W[0][3], r12)
			r12 = fma(r10, W[1][3], r9)
			r9 = fma(r6, W[3][2], r8)
			r8 = fma(r10, W[2][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r10, W[3][3], r9)
			r9 = (r8 + W[2][4])
			r8 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + W[3][4])
			r12 = (r9 + (-0.10000000149011612))
			r9 = fma(r10, W[9][3], r7)
			r7 = fma(r11, W[7][2], r8)
			r8 = fma(r11, W[6][2], r14)
			r14 = (r5 * W[11][1])
			r11 = (r5 * W[8][1])
			r5 = (r9 + W[9][4])
			r9 = fma(r12, W[7][3], r7)
			r7 = fma(r12, W[6][3], r8)
			r8 = fma(r6, W[11][2], r14)
			r14 = fma(r6, W[8][2], r11)
			r11 = fma(r13, W[7][4], r9)
			r9 = fma(r13, W[6][4], r7)
			r7 = (1.0 / r11)
			r11 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[8][3], r14)
			r10 = (r11 + W[11][4])
			r11 = (r9 * r7)
			r9 = (r8 + W[8][4])
			r8 = (r11 * r10)
			r2 = r9
			r4 = r5
			r1 = r8
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

