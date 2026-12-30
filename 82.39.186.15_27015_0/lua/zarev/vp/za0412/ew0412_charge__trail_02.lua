-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_charge__trail_02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = sqrt(r2)
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r7)
			r9 = (r4 > 0.0)
			r4 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			if r9 then
				r4 = rsq(r2)
				r2 = r4
			else
				r2 = 0
			end
			r4 = r2
			if (not r9) then
				r4 = 0
			end
			K[9] = r4
			if r10 then
				r2 = rsq(r7)
				r7 = r2
			else
				r7 = 0
			end
			r2 = mn(0.0, r6)
			r12 = r7
			if r11 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = r8
			if r9 then
				r14 = (r4 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[30] = r15
			if r9 then
				r15 = (r4 * D[9][1])
				r14 = r15
			else
				r14 = 0
			end
			K[29] = r14
			if r9 then
				r14 = (r4 * D[10][1])
				K[9] = r14
			end
			if (not r9) then
				K[29] = 0
			end
			if (not r9) then
				K[30] = 0
			end
			r9 = (r2 + (-0.0))
			r2 = clamp(r9, 0.0, 1.0)
			if r10 then
				r9 = (r7 * D[8][2])
				r14 = r9
			else
				r14 = 0
			end
			K[8] = r14
			if r10 then
				r14 = (r7 * D[9][2])
				r9 = r14
			else
				r9 = 0
			end
			K[12] = r9
			if r10 then
				r9 = (r7 * D[10][2])
				r12 = r9
			end
			K[26] = r12
			if (not r10) then
				K[26] = 0
			end
			if (not r10) then
				K[12] = 0
			end
			r12 = (r2 + r5)
			if r11 then
				r5 = (r8 * D[8][3])
				r2 = r5
			else
				r2 = 0
			end
			K[28] = r2
			if r11 then
				r2 = (r8 * D[9][3])
				r5 = r2
			else
				r5 = 0
			end
			K[27] = r5
			if r11 then
				r5 = (r8 * D[10][3])
				r13 = r5
			end
			K[18] = r13
			if (not r10) then
				K[8] = 0
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if (not r11) then
				K[28] = 0
			end
			r11 = (1.0 / r3)
			r3 = (r1 * r11)
			r11 = A.RandomAttr[2]
			r10 = A.ScaleAttr[2]
			r13 = (r6 * 2.0)
			r5 = floor(r13)
			r13 = A.RandomAttr[3]
			r8 = (r11 * 2.0)
			r2 = floor(r8)
			r8 = (r5 > 0.0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (r2 > 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (r2 < 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = (r5 < 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r2)
			r2 = (r7 + r8)
			r7 = (0.0 - r5)
			r5 = (r9 + r7)
			r9 = (r13 * 2.0)
			r7 = floor(r9)
			r9 = (r2 * 0)
			r2 = (r6 + r11)
			r8 = (r6 + r13)
			r14 = (r11 + r13)
			r4 = (r3 + 0)
			r15 = (r5 * 0)
			r5 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r18 = fma(r2, 0.5, (-0.5))
			r2 = fma(r8, 0.5, (-0.5))
			r8 = fma(r14, 0.5, (-0.5))
			r14 = fma(r4, 0.04999995231628418, 1)
			r19 = (r7 > 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r18 * 0)
			r18 = (r7 < 0.0)
			r7 = (r18 and 1.0 or 0.0)
			r18 = (r2 * 0)
			r2 = fma(r4, 0, 1)
			r21 = fma(r19, 2.0, 0)
			r19 = (0.0 - r7)
			r7 = (r20 + r19)
			r20 = fma(r18, 2.0, 0)
			r18 = fma(r4, 0.04999995231628418, 1)
			r4 = (r21 * r9)
			r19 = (r7 * 0)
			r7 = (r8 * 0)
			r8 = (r20 * r15)
			r22 = (r9 * r5)
			r9 = fma(r4, (-2.0), r21)
			r4 = (r19 * r16)
			r21 = (r15 * r17)
			r15 = fma(r8, (-2.0), r20)
			r8 = fma(r22, (-2.0), r5)
			r5 = (r3 >= 0)
			r22 = (r5 and 1.0 or 0.0)
			r5 = fma(r7, 2.0, 0)
			r7 = fma(r4, (-2.0), r16)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r21, (-2.0), r17)
			r17 = (r6 + (-0.5))
			r6 = (r13 + (-0.5))
			r13 = fma(r22, (-1), 1)
			r21 = fma(r22, (-1), 1)
			r4 = fma(r22, (-1), 1)
			r20 = (0.0 - r3)
			r23 = fma(r22, r20, r22)
			r20 = (r5 * r19)
			r19 = (r11 + (-0.5))
			r11 = fma(r17, 6.2831854820251465, r8)
			r17 = fma(r6, 6.2831854820251465, r16)
			r16 = A.ScaleAttr[3]
			r6 = fma(r20, (-2.0), r5)
			r5 = fma(r19, 6.2831854820251465, r7)
			r7 = fma(r9, r1, r11)
			r11 = fma(r15, r1, r17)
			r15 = fma(r2, r23, r21)
			r2 = fma(r14, r23, r13)
			r13 = fma(r18, r23, r4)
			r18 = fma(r6, r1, r5)
			r1 = fma(r3, 1, r15)
			r15 = sin(r7)
			r5 = cos(r7)
			r7 = fma(r3, 1.0499999523162842, r2)
			r2 = cos(r11)
			r6 = sin(r11)
			r11 = fma(r3, 1.0499999523162842, r13)
			r13 = sin(r18)
			r3 = (r1 * r10)
			r1 = (r12 * r7)
			r12 = (r11 * r16)
			K[14] = (r3 * D[3][3])
			r3 = cos(r18)
			r18 = (r15 * r2)
			r16 = (r6 * r5)
			r11 = (r15 * r6)
			r7 = (r2 * r5)
			K[7] = (r1 * D[3][2])
			r1 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			K[21] = (r12 * D[3][4])
			r12 = (0.0 - r16)
			K[22] = fma(r13, r18, r12)
			r12 = (0.0 - r18)
			K[24] = fma(r13, r16, r12)
			K[25] = fma(r13, r11, r7)
			K[15] = (r2 * r3)
			K[13] = (r6 * r3)
			K[11] = fma(r13, r7, r11)
			K[10] = (r15 * r3)
			K[20] = (r5 * r3)
			r5 = (r1 * D[4][1])
			K[16] = (0.0 - r13)
			r13 = (r1 * D[6][1])
			r3 = (r1 * D[5][1])
			r1 = fma(r10, D[4][2], r5)
			r5 = fma(r10, D[5][2], r3)
			r3 = fma(r23, D[4][3], r1)
			r1 = fma(r10, D[6][2], r13)
			r13 = fma(r23, D[5][3], r5)
			K[23] = (r3 + D[4][4])
			r3 = fma(r23, D[6][3], r1)
			K[19] = (r13 + D[5][4])
			K[17] = (r3 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[14] * r8)
			r8 = (K[7] * r6)
			r6 = (r5 * K[22])
			r9 = (K[21] * r7)
			r7 = (r5 * K[25])
			r10 = fma(r8, K[15], r6)
			r6 = fma(r8, K[13], r7)
			r7 = (r5 * K[10])
			r11 = fma(K[11], r9, r10)
			r10 = (0.0 * r5)
			r5 = fma(K[24], r9, r6)
			r6 = fma(r8, K[16], r7)
			r7 = (0.0 + r11)
			r11 = fma(0.0, r8, r10)
			r10 = (0.0 + r5)
			r5 = fma(K[20], r9, r6)
			r6 = (r7 * K[30])
			r8 = (r7 * K[29])
			r12 = fma(0.0, r9, r11)
			r9 = (0.0 + r5)
			r5 = fma(r10, K[8], r6)
			r6 = (r7 * K[9])
			r7 = fma(r10, K[12], r8)
			r8 = fma(r9, K[28], r5)
			r5 = (r12 + 1.0)
			r12 = fma(r10, K[26], r6)
			r6 = fma(r9, K[27], r7)
			r7 = fma(K[23], r5, r8)
			r8 = fma(r9, K[18], r12)
			r9 = fma(K[19], r5, r6)
			r6 = (r7 * W[0][1])
			r12 = (r7 * W[1][1])
			r10 = fma(K[17], r5, r8)
			r8 = (r7 * W[2][1])
			r5 = (r7 * W[9][1])
			r11 = fma(r9, W[0][2], r6)
			r6 = fma(r9, W[1][2], r12)
			r12 = (r7 * W[3][1])
			r13 = fma(r9, W[2][2], r8)
			r8 = fma(r9, W[9][2], r5)
			r5 = fma(r10, W[0][3], r11)
			r11 = fma(r10, W[1][3], r6)
			r6 = fma(r9, W[3][2], r12)
			r12 = fma(r10, W[2][3], r13)
			r13 = fma(r10, W[9][3], r8)
			r8 = (r5 + W[0][4])
			r5 = (r11 + W[1][4])
			r11 = fma(r10, W[3][3], r6)
			r6 = (r12 + W[2][4])
			r12 = (r13 + W[9][4])
			r13 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r11 + W[3][4])
			r11 = (r6 + 0.10000000149011612)
			r6 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r14)
			r5 = (r7 * W[11][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r11, W[7][3], r6)
			r6 = fma(r11, W[6][3], r13)
			r13 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[8][2], r14)
			r14 = fma(r8, W[7][4], r7)
			r7 = fma(r8, W[6][4], r6)
			r8 = (1.0 / r14)
			r14 = fma(r10, W[11][3], r13)
			r13 = fma(r10, W[8][3], r5)
			r5 = (r14 + W[11][4])
			r14 = (r7 * r8)
			r7 = (r13 + W[8][4])
			r13 = (r14 * r5)
			r3 = r7
			r4 = r12
			r1 = r13
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

