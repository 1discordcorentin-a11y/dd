-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__lightning_main_behind.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r7 = (r1 + D[2][4])
			r8 = A.ScaleAttr[4]
			r9 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r12 = (r4 * 2.0)
			r13 = floor(r12)
			r12 = (r5 * 2.0)
			r14 = floor(r12)
			r12 = (r7 * r7)
			r15 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r18 = (r2 * 2.0)
			r19 = floor(r18)
			r18 = (r12 * 0)
			r12 = (r18 * 0.5)
			r20 = (r12 * 0)
			r12 = (r18 * 0.5)
			r21 = (r12 * (-1))
			r12 = (r18 * 0.5)
			r18 = (r12 * 0)
			r12 = fma(r7, r15, r20)
			r20 = fma(r7, r16, r21)
			r16 = (r4 + r5)
			r21 = (r13 < 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = fma(r12, r8, r9)
			r9 = (r13 > 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = fma(r7, r17, r18)
			r7 = (r14 < 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = fma(r20, r8, r10)
			r10 = (r14 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r21 * D[4][1])
			r20 = (r19 < 0.0)
			r18 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.11999999731779099))
			r12 = (r19 > 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = fma(r9, r8, r11)
			r8 = (r3 >= 0.15999999642372131)
			r11 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, D[4][2], r10)
			r10 = (0.0 - r15)
			r15 = (r10 + r13)
			r13 = fma(r20, 0, 1)
			r10 = (0.0 - r18)
			r18 = (r10 + r19)
			r10 = fma(r20, 12.999999813735482, 0.62000000476837158)
			r20 = (r3 >= 0.11999999731779099)
			r3 = (r20 and 1.0 or 0.0)
			r20 = fma(r12, D[4][3], r8)
			r8 = (r21 * D[6][1])
			r19 = (0.0 - r17)
			r17 = (r19 + r14)
			K[12] = (r20 + D[4][4])
			r20 = fma(r7, D[6][2], r8)
			r8 = fma(r16, 0.5, (-0.5))
			r16 = (0.0 - K[12])
			r14 = (r16 + W[17][1])
			r16 = fma(r12, D[6][3], r20)
			r20 = (r5 + r2)
			r19 = fma(r3, (-0.62000000476837158), 0.62000000476837158)
			r9 = fma(r3, (-1), 1)
			r22 = (r1 * 0.014355279354681791)
			r1 = abs(r14)
			r23 = (r1 == 0.0)
			K[13] = (r16 + D[6][4])
			r16 = (r8 * 0)
			r8 = r9
			r1 = fma(r20, 0.5, (-0.5))
			r20 = (0.0 - r3)
			r24 = fma(r11, r20, r3)
			r3 = (0.0 - K[13])
			r20 = (r3 + W[17][3])
			r3 = exp2(r22)
			r22 = (r4 + r2)
			r25 = (r1 * 0)
			r1 = fma(r10, r24, r19)
			r10 = abs(r20)
			r19 = (r10 == 0.0)
			r10 = (r19 and r23)
			r19 = fma(r22, 0.5, (-0.5))
			r22 = (r21 * D[5][1])
			r21 = (r15 * 1)
			r15 = A.ScaleAttr[2]
			r26 = fma(r13, r24, r9)
			r9 = (r17 * 1)
			r17 = fma(r11, 1.1399999856948853, r1)
			r1 = ((r10 and tobit(-1) or 0))
			r24 = fma(r3, 100.00009536752259, (-100.00009536752259))
			r3 = (r19 * 0)
			r19 = fma(r16, 2.0, 0)
			r16 = fma(r7, D[5][2], r22)
			r7 = (r18 * 0)
			r18 = fma(r11, 1, r26)
			r11 = (r4 + (-0.5))
			if r10 then
				r4 = (0.0 - K[13])
				r26 = (0.0 - W[17][3])
				r22 = (r4 < r26)
				r4 = ((r22 and tobit(-1) or 0))
			else
				r4 = 0
			end
			r22 = fma(r3, 2.0, 0)
			r3 = fma(r25, 2.0, 0)
			r25 = (r19 * r9)
			r9 = (0.0 - K[12])
			r26 = (0.0 - W[17][1])
			r13 = (r9 > r26)
			r9 = (r13 and r10)
			r13 = fma(r12, D[5][3], r16)
			r12 = (r2 + (-0.5))
			r2 = (r22 * r21)
			r21 = (r3 * r7)
			r7 = fma(r25, (-2.0), r19)
			r19 = (r11 * 0)
			r11 = (r5 + (-0.5))
			r5 = abs(r20)
			r25 = (r5 == 0.0)
			r5 = (((r25 and tobit(-1) or 0)) == 0)
			r16 = (((r25 and tobit(-1) or 0)) < 0)
			K[10] = (r13 + D[5][4])
			r13 = r19
			if r10 then
				r25 = bnot(r4)
				r4 = (((r25 ~= 0)) and 0.0 or 3.1415927410125732)
				r8 = r4
			end
			r4 = (0.0 - W[17][1])
			r25 = (K[12] + r4)
			r4 = fma(r21, (-2.0), r3)
			r21 = fma(r2, (-2.0), r22)
			r2 = (r12 * 0)
			r12 = (r11 * 0)
			r11 = f2i(r8)
			r22 = f2i(r21)
			if r10 then
				r3 = (0.0 - r8)
				r8 = (r3 + (-0.0))
				r3 = f2i(r8)
			else
				r3 = (-1027080179)
			end
			r8 = (0.0 - W[17][2])
			r26 = (K[10] + r8)
			r8 = (r25 * r25)
			r25 = (r18 * r15)
			r18 = fma(r21, r24, r2)
			r2 = (r6 * r17)
			if r9 then
				r11 = r3
			end
			r3 = fma(r7, r24, r19)
			r7 = fma(r4, r24, r12)
			r24 = fma(r26, r26, r8)
			if r10 then
				r22 = r11
			end
			r11 = (not r5)
			r5 = (r16 or r11)
			r16 = (r23 and r5)
			r5 = r22
			r23 = i2f(r22)
			if (not r16) then
				r16 = abs(r14)
				r22 = (r16 == i2f(2139095040))
				r16 = abs(r20)
				r11 = (r16 == i2f(2139095040))
				r16 = (((r11 and tobit(-1) or 0)) == 0)
				r10 = (((r11 and tobit(-1) or 0)) < 0)
				r11 = abs(r20)
				r26 = (r11 == i2f(2139095040))
				r11 = (r26 and r22)
				if r11 then
					r26 = (0.0 - K[13])
					r8 = (0.0 - W[17][3])
					r12 = (r26 < r8)
					r1 = ((r12 and tobit(-1) or 0))
				end
				if r11 then
					r5 = 1061752795
				end
				r12 = (0.0 - K[12])
				r26 = (0.0 - W[17][1])
				r8 = (r12 > r26)
				r26 = (r8 and r11)
				r8 = i2f(r5)
				if r11 then
					r12 = bnot(r1)
					r1 = (((r12 ~= 0)) and i2f(r5) or 2.356194496154785)
					r8 = r1
				end
				r1 = r8
				if r11 then
					r11 = (0.0 - r8)
					r8 = (r11 + (-0.0))
					r13 = r8
				end
				if r26 then
					r1 = r13
				end
				r13 = (not r16)
				r16 = (r10 or r13)
				r10 = (r22 and r16)
				r23 = r1
				if (not r10) then
					r10 = abs(r14)
					r1 = abs(r20)
					r16 = mx(r10, r1)
					r1 = abs(r14)
					r10 = abs(r20)
					r22 = mn(r1, r10)
					r10 = (0.0 - K[13])
					r1 = (0.0 - W[17][3])
					r13 = (r10 < r1)
					r10 = (r16 >= 16.0)
					r1 = r16
					r26 = r22
					if r10 then
						r8 = (r16 * 0.0625)
						r1 = r8
					end
					if r10 then
						r10 = (r22 * 0.0625)
						r26 = r10
					end
					r10 = (1.0 / r1)
					r1 = abs(r14)
					r14 = abs(r20)
					r20 = (r1 > r14)
					r1 = (r10 * r26)
					r26 = (r1 * r1)
					r10 = (r26 + 11.3353882)
					r14 = fma(r26, (-0.8233629465103149), (-5.67486715))
					r22 = fma(r26, r10, 28.84246826171875)
					r10 = fma(r26, r14, (-6.565555095672607))
					r14 = fma(r26, r22, 19.696670532226562)
					r22 = (r26 * r10)
					r26 = (1.0 / r14)
					r14 = (r1 * r22)
					r22 = fma(r26, r14, r1)
					r1 = r22
					if r20 then
						r20 = (0.0 - r22)
						r22 = (r20 + 1.57079637)
						r1 = r22
					end
					r22 = (0.0 - K[12])
					r20 = (0.0 - W[17][1])
					r26 = (r22 > r20)
					r20 = r1
					if r13 then
						r13 = (0.0 - r1)
						r1 = (r13 + 3.14159274)
						r20 = r1
					end
					r23 = r20
					if r26 then
						r26 = (0.0 - r20)
						r20 = (r26 + (-0.0))
						r23 = r20
					end
				end
			end
			r20 = (0.0 - r23)
			r23 = (r7 + r20)
			K[9] = (r2 * D[3][2])
			r2 = sin(r3)
			r7 = (0.0 - W[17][3])
			r20 = (K[13] + r7)
			r7 = cos(r18)
			r26 = cos(r3)
			r3 = sin(r18)
			r18 = sin(r23)
			K[11] = (r25 * D[3][3])
			r25 = cos(r23)
			r23 = fma(r20, r20, r24)
			r24 = sqrt(r23)
			K[18] = (r7 * r26)
			K[7] = (r2 * r7)
			r23 = (r2 * r18)
			r20 = (r26 * r25)
			K[14] = (0.0 - r3)
			K[17] = (r7 * r25)
			r7 = (r2 * r25)
			r2 = (r26 * r18)
			K[8] = fma(r3, r20, r23)
			r20 = mn(r24, 5)
			r24 = (0.0 - r2)
			K[16] = fma(r3, r7, r24)
			K[15] = (r20 * 0.20000000000000001)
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
			r5 = (K[11] * r8)
			r8 = (r5 * K[14])
			r7 = (r5 * K[18])
			r6 = (r5 * K[7])
			r5 = fma(r9, K[17], r8)
			r8 = fma(r9, K[8], r7)
			r7 = (0.0 + r5)
			r5 = fma(r9, K[16], r6)
			r6 = (0.0 + r8)
			r8 = fma(K[15], r7, K[12])
			r7 = (0.0 + r5)
			r5 = fma(K[15], r6, K[10])
			r6 = (r8 * W[0][1])
			r9 = fma(K[15], r7, K[13])
			r7 = (r8 * W[1][1])
			r10 = (r8 * W[2][1])
			r11 = (r8 * W[9][1])
			r12 = fma(r5, W[0][2], r6)
			r6 = fma(r5, W[1][2], r7)
			r7 = fma(r5, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r13 = fma(r5, W[9][2], r11)
			r11 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[1][3], r6)
			r6 = fma(r9, W[2][3], r7)
			r7 = fma(r5, W[3][2], r10)
			r10 = fma(r9, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r6 + W[2][4])
			r6 = fma(r9, W[3][3], r7)
			r7 = (r10 + W[9][4])
			r10 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + (-0.10000000149011612))
			r12 = (r6 + W[3][4])
			r6 = fma(r11, W[7][2], r10)
			r10 = fma(r11, W[6][2], r14)
			r14 = (r8 * W[11][1])
			r11 = (r8 * W[8][1])
			r8 = fma(r13, W[7][3], r6)
			r6 = fma(r13, W[6][3], r10)
			r13 = fma(r5, W[11][2], r14)
			r14 = fma(r5, W[8][2], r11)
			r11 = fma(r12, W[7][4], r8)
			r8 = fma(r12, W[6][4], r6)
			r6 = (1.0 / r11)
			r11 = fma(r9, W[11][3], r13)
			r13 = fma(r9, W[8][3], r14)
			r14 = (r11 + W[11][4])
			r11 = (r13 + W[8][4])
			r13 = (r8 * r6)
			r6 = (r13 * r14)
			r2 = r11
			r4 = r7
			r1 = r6
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

