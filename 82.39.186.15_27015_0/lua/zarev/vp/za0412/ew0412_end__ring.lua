-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_end__ring.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[26] = r6
			else
				K[26] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[21] = r6
			else
				K[21] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r3 + 0)
			r7 = (r4 * 2.0)
			r10 = floor(r7)
			r7 = (r2 * 2.0)
			r12 = floor(r7)
			r7 = (r11 * 2.0)
			r9 = floor(r7)
			r7 = (r10 > 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = (r2 + r11)
			r13 = (r10 < 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (r4 + r11)
			r14 = (r12 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r12 > 0.0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r10)
			r10 = (r14 + r6)
			r6 = (r9 < 0.0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = fma(r5, 0.43000006675720215, 1.3999999761581421)
			r16 = (0.0 - r15)
			r15 = (r16 + r12)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, 0.5, (-0.5))
			r7 = fma(r13, 0.5, (-0.5))
			r13 = (r15 * 0)
			r15 = (r4 + r2)
			r12 = fma(r5, 0.43000006675720215, 1.3999999761581421)
			r17 = (0.0 - r14)
			r14 = (r17 + r9)
			r17 = fma(r5, 0.43000006675720215, 1.3999999761581421)
			r5 = fma(r15, 0.5, (-0.5))
			r15 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r19 = (r3 >= 1)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r3 >= 0)
			r3 = (r19 and 1.0 or 0.0)
			r19 = (r5 * 0.034906584769487381)
			r5 = (r16 * 0)
			r16 = (r7 * 0)
			r7 = (r14 * 0)
			r14 = fma(r3, (-1.3999999761581421), 1.3999999761581421)
			r21 = fma(r3, (-1.3999999761581421), 1.3999999761581421)
			r22 = fma(r3, (-1.3999999761581421), 1.3999999761581421)
			r23 = fma(r19, 2.0, 0.069813169538974762)
			r19 = fma(r5, 2.0, 0)
			r5 = (0.0 - r3)
			r24 = fma(r20, r5, r3)
			r5 = fma(r16, 2.0, 0)
			r16 = (r10 * 0)
			r10 = (r19 * r7)
			r3 = fma(r12, r24, r21)
			r21 = (r13 * r15)
			r12 = (r7 * r9)
			r7 = (r16 * r18)
			r25 = A.ScaleAttr[3]
			r26 = (r23 * r13)
			r13 = fma(r10, (-2.0), r19)
			r10 = fma(r21, (-2.0), r15)
			r15 = fma(r12, (-2.0), r9)
			r9 = fma(r7, (-2.0), r18)
			r18 = (r5 * r16)
			r16 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = fma(r6, r24, r14)
			r6 = fma(r26, (-2.0), r23)
			r23 = A.ScaleAttr[2]
			r26 = fma(r18, (-2.0), r5)
			r5 = A.ScaleAttr[4]
			r18 = fma(r16, 6.2831854820251465, r15)
			r15 = fma(r2, 6.2831854820251465, r10)
			r10 = fma(r4, 6.2831854820251465, r9)
			r9 = fma(r17, r24, r22)
			r22 = (r1 + D[2][4])
			r24 = fma(r20, 1.8300000429153442, r11)
			r11 = fma(r13, r1, r18)
			r18 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r4 = fma(r6, r1, r15)
			r6 = fma(r26, r1, r10)
			r10 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r15 = (r22 * r22)
			r2 = fma(r20, 1.8300000429153442, r3)
			r3 = fma(r20, 1.8300000429153442, r9)
			K[30] = sin(r11)
			r20 = cos(r4)
			r9 = (r15 * 0)
			r15 = sin(r4)
			r4 = sin(r6)
			r16 = cos(r6)
			r6 = (r8 * r24)
			r24 = (r2 * r23)
			r2 = (r3 * r25)
			r3 = (r9 * 0.5)
			r25 = (r3 * 1)
			r3 = (r9 * 0.5)
			r23 = (r3 * 0)
			r3 = (r9 * 0.5)
			r9 = (r3 * 0)
			r3 = fma(r22, r18, r9)
			r18 = fma(r22, r13, r25)
			r13 = cos(r11)
			K[16] = (r2 * D[3][4])
			r2 = (r16 * r15)
			r11 = (r4 * r20)
			K[22] = (r6 * D[3][2])
			r6 = (r4 * r15)
			r25 = (r16 * r20)
			K[18] = (r24 * D[3][3])
			r24 = (0.0 - r11)
			K[8] = fma(K[30], r2, r24)
			r24 = fma(r22, r17, r23)
			K[28] = fma(K[30], r6, r25)
			K[24] = (r13 * r16)
			K[13] = (r13 * r4)
			r4 = fma(K[30], r25, r6)
			K[14] = (r13 * r15)
			r15 = fma(r24, r5, r26)
			r24 = (0.0 - r2)
			r2 = fma(K[30], r11, r24)
			r11 = fma(r3, r5, r10)
			K[15] = (0.0 - r4)
			r4 = fma(r18, r5, r1)
			K[25] = (0.0 - r2)
			r2 = (r13 * r20)
			r13 = (r11 * D[4][1])
			r20 = (r11 * D[6][1])
			r18 = (r11 * D[5][1])
			K[29] = (0.0 - r2)
			r2 = fma(r4, D[4][2], r13)
			r13 = fma(r4, D[6][2], r20)
			r20 = fma(r4, D[5][2], r18)
			r18 = fma(r15, D[4][3], r2)
			r2 = fma(r15, D[5][3], r20)
			K[19] = (r18 + D[4][4])
			r18 = fma(r15, D[6][3], r13)
			K[10] = (r2 + D[5][4])
			K[17] = (r18 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-2), r6)
			r6 = (K[16] * r7)
			r7 = (K[22] * r8)
			r8 = (K[18] * r5)
			r5 = (r6 * K[8])
			r9 = (r6 * K[28])
			r10 = fma(r7, K[24], r5)
			r5 = fma(r7, K[13], r9)
			r9 = fma(r8, K[15], r10)
			r10 = (K[14] * r6)
			r11 = (0.0 * r6)
			r6 = fma(r8, K[25], r5)
			r5 = (0.0 + r9)
			r9 = (0.0 - r7)
			r12 = fma(K[30], r9, r10)
			r10 = fma(0.0, r7, r11)
			r11 = (0.0 + r6)
			r6 = (r5 * K[26])
			r7 = fma(r8, K[29], r12)
			r12 = fma(r11, K[23], r6)
			r6 = (r5 * K[21])
			r9 = (r5 * K[27])
			r5 = (0.0 - r8)
			r8 = fma(0.0, r5, r10)
			r10 = (0.0 + r7)
			r7 = fma(r11, K[7], r6)
			r6 = fma(r11, K[11], r9)
			r9 = (r8 + 1.0)
			r8 = fma(r10, K[20], r12)
			r12 = fma(r10, K[12], r7)
			r7 = fma(r10, K[9], r6)
			r6 = fma(K[19], r9, r8)
			r8 = fma(K[10], r9, r12)
			r12 = (r6 * W[11][1])
			r10 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r5 = (r6 * W[10][1])
			r6 = fma(K[17], r9, r7)
			r9 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r11)
			r11 = fma(r8, W[10][2], r5)
			r5 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r10)
			r10 = fma(r6, W[10][3], r11)
			r11 = (r5 + W[11][4])
			r5 = (r9 + W[9][4])
			r9 = (r12 + W[8][4])
			r12 = (r10 + W[10][4])
			r3 = r9
			r4 = r5
			r1 = r12
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

