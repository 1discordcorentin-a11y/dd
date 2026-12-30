-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_bullet__glow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[1]
			r4 = (D[9][1] * D[9][1])
			r5 = A.RandomAttr[3]
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[8][2], D[8][2], r6)
			r6 = (r3 + r2)
			r8 = (r2 + r5)
			r9 = (r3 + r5)
			r10 = (D[10][1] * D[10][1])
			r11 = fma(r6, 0.5, (-0.5))
			r6 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = fma(D[10][2], D[10][2], r10)
			r10 = fma(D[8][3], D[8][3], r4)
			r4 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r3)
			r15 = (r12 * 1)
			r12 = (r13 * 1)
			r13 = (r7 + (-0.0))
			r7 = clamp(r13, 0.0, 1.0)
			r13 = fma(D[10][3], D[10][3], r14)
			K[20] = (r12 * D[3][4])
			K[22] = (r15 * D[3][3])
			r15 = (r7 + r9)
			r7 = (r2 * 2.0)
			r9 = (r5 * 2.0)
			r12 = floor(r7)
			r7 = floor(r9)
			r9 = (r3 * 2.0)
			r14 = floor(r9)
			r9 = (r12 < 0.0)
			r16 = (r9 and 1.0 or 0.0)
			r9 = (r7 < 0.0)
			r17 = (r9 and 1.0 or 0.0)
			r9 = (r7 > 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = (r12 > 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = (r8 * 0)
			r8 = (r14 < 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = (r14 > 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r11 * 0)
			r11 = (0.0 - r16)
			r16 = (r11 + r12)
			r12 = (0.0 - r18)
			r18 = (r12 + r14)
			r12 = fma(r9, 2.0, 0)
			r9 = fma(r8, 2.0, 0)
			r8 = (r6 * 0)
			r6 = fma(r8, 2.0, 0)
			r8 = sqrt(r10)
			r14 = (0.0 - r17)
			r17 = (r14 + r7)
			r7 = sqrt(r4)
			r14 = sqrt(r13)
			r11 = r10
			r19 = r13
			r20 = r4
			r21 = (r8 > 0.0)
			K[28] = (r7 > 0.0)
			r7 = (r17 * 0)
			K[17] = (r14 > 0.0)
			r14 = (r15 * 1)
			r15 = (r16 * 0)
			r16 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			K[32] = (r14 * D[3][2])
			r14 = (r18 * 0)
			r18 = (r9 * r15)
			r22 = (r6 * r7)
			r23 = (r12 * r14)
			r24 = (r7 * r17)
			r7 = (r14 * r8)
			r14 = fma(r18, (-2.0), r9)
			r18 = (r15 * r16)
			r15 = fma(r22, (-2.0), r6)
			r6 = fma(r24, (-2.0), r17)
			r24 = (r1 + D[2][4])
			r17 = fma(r18, (-2.0), r16)
			r18 = fma(r7, (-2.0), r8)
			r7 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r22 = (r24 * r24)
			r9 = fma(r23, (-2.0), r12)
			r12 = (r22 * 0)
			r22 = (r12 * 0.5)
			r23 = (r22 * (-1))
			r22 = (r12 * 0.5)
			r25 = (r22 * 0)
			r22 = (r12 * 0.5)
			r12 = (r22 * 0)
			r22 = (r3 + (-0.5))
			r3 = (r5 + (-0.5))
			r5 = fma(r22, 0, r17)
			r17 = fma(r3, 0, r18)
			r18 = (r2 + (-0.5))
			r2 = fma(r24, r7, r12)
			r7 = fma(r24, r8, r23)
			r23 = A.ScaleAttr[4]
			r8 = fma(r24, r16, r25)
			r25 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r12 = fma(r18, 0, r6)
			r6 = fma(r14, r1, r5)
			r14 = fma(r9, r1, r17)
			r17 = fma(r15, r1, r12)
			if r21 then
				r12 = rsq(r10)
				r11 = r12
			end
			r12 = r11
			if K[17] then
				r10 = rsq(r13)
				r19 = r10
			end
			r10 = fma(r2, r23, r25)
			r25 = fma(r8, r23, r16)
			r8 = fma(r7, r23, r24)
			r24 = (r10 * D[6][1])
			r23 = sin(r6)
			r7 = (r10 * D[4][1])
			r16 = cos(r6)
			r6 = (r10 * D[5][1])
			r10 = cos(r14)
			r2 = fma(r8, D[6][2], r24)
			r24 = sin(r14)
			r14 = fma(r8, D[4][2], r7)
			r7 = fma(r8, D[5][2], r6)
			r8 = cos(r17)
			r6 = sin(r17)
			K[7] = (r10 * r23)
			K[21] = (r10 * r16)
			K[8] = (0.0 - r24)
			r17 = (r23 * r8)
			r13 = (r16 * r6)
			r15 = (r23 * r6)
			K[9] = (r10 * r8)
			K[10] = (r10 * r6)
			r6 = (r8 * r16)
			r8 = (0.0 - r13)
			K[12] = fma(r24, r17, r8)
			r8 = (0.0 - r17)
			K[13] = fma(r24, r13, r8)
			K[16] = fma(r24, r6, r15)
			K[19] = fma(r24, r15, r6)
			r24 = K[10]
			if K[28] then
				r6 = rsq(r4)
				r24 = r6
			end
			r6 = r24
			if r21 then
				r4 = (r11 * D[10][1])
				r20 = r4
			end
			K[27] = r20
			if r21 then
				r20 = (r11 * D[8][1])
				r4 = r20
			else
				r4 = 0
			end
			K[26] = r4
			if (not r21) then
				K[27] = 0
			end
			if r21 then
				r4 = (r11 * D[9][1])
				r12 = r4
			end
			K[24] = r12
			if (not r21) then
				K[26] = 0
			end
			if (not r21) then
				K[24] = 0
			end
			if K[28] then
				r21 = (r24 * D[10][2])
				r12 = r21
			else
				r12 = 0
			end
			K[30] = r12
			if K[28] then
				K[34] = (r24 * D[9][2])
			end
			if (not K[28]) then
				K[30] = 0
			end
			if K[28] then
				r12 = (r24 * D[8][2])
				r6 = r12
			end
			K[25] = r6
			if (not K[28]) then
				K[25] = 0
			end
			r6 = fma(r25, D[4][3], r14)
			if K[17] then
				K[18] = (r19 * D[8][3])
			end
			if K[17] then
				K[23] = (r19 * D[10][3])
			end
			if K[17] then
				r14 = (r19 * D[9][3])
				r19 = r14
			else
				r19 = 0
			end
			r14 = fma(r25, D[6][3], r2)
			r2 = fma(r25, D[5][3], r7)
			K[33] = r19
			if (not K[17]) then
				K[33] = 0
			end
			K[31] = (r6 + D[4][4])
			K[29] = (r14 + D[6][4])
			K[15] = (r2 + D[5][4])
			r2 = (K[31] * W[11][1])
			r14 = (K[31] * W[10][1])
			r6 = fma(K[15], W[11][2], r2)
			r2 = fma(K[15], W[10][2], r14)
			r14 = fma(K[29], W[11][3], r6)
			r6 = fma(K[29], W[10][3], r2)
			r2 = (r14 + W[11][4])
			r14 = (r6 + W[10][4])
			r6 = fma(0.0, r2, r14)
			r19 = fma(0.0, r14, r2)
			r14 = (1.0 / r19)
			r19 = (r6 * 0.019999999552965164)
			r2 = (0.0 - r14)
			r25 = fma(r19, r2, 0.019999999552965164)
			r2 = (0.0 - r25)
			r25 = (r6 + r2)
			r2 = (r14 * r25)
			r25 = (0.0 - W[18][2])
			r14 = fma(r2, W[18][4], r25)
			r2 = (1.0 / r14)
			r14 = (0.0 - W[18][3])
			r25 = fma(r2, r14, 0)
			r14 = (r25 * 0.10000000000000001)
			r25 = clamp(r14, 0.0, 1.0)
			K[14] = (r25 <= 0.0)
			if (not K[14]) then
			else
				K[11] = (W[18][2] * 5.0)
			end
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[22] * r5)
			r5 = (K[20] * r7)
			r7 = (K[32] * r8)
			r8 = nx
			r9 = ny
			r10 = nz
			r11 = (r6 * K[8])
			r12 = (K[21] * r9)
			r9 = (r6 * K[21])
			r13 = (r6 * K[7])
			r14 = (0.0 * r6)
			r6 = fma(r7, K[9], r11)
			r11 = fma(r7, K[16], r9)
			r9 = fma(K[16], r8, r12)
			r12 = fma(0.0, r7, r14)
			r14 = fma(r7, K[12], r13)
			r7 = fma(K[10], r5, r6)
			r6 = r9
			r13 = fma(0.0, r5, r12)
			r12 = fma(K[13], r5, r11)
			r11 = fma(K[13], r10, r9)
			r10 = r11
			r11 = (0.0 + r7)
			if K[28] then
				r6 = K[34]
			end
			r7 = r6
			if (not K[28]) then
				r7 = 0
			end
			r6 = (0.0 + r12)
			r12 = (r11 * K[27])
			r9 = (r11 * K[26])
			r8 = fma(K[19], r5, r14)
			r5 = (r11 * K[24])
			r11 = fma(r6, K[30], r12)
			r12 = r9
			if K[17] then
				r10 = K[18]
			end
			r14 = fma(r6, K[25], r9)
			r9 = r10
			if (not K[17]) then
				r9 = 0
			end
			if K[17] then
				r12 = K[23]
			end
			r10 = r12
			r12 = (0.0 + r8)
			r8 = fma(r6, r7, r5)
			if (not K[17]) then
				r10 = 0
			end
			r5 = fma(r12, r9, r14)
			r14 = (r13 + 1.0)
			r13 = fma(r12, r10, r11)
			r10 = fma(r12, K[33], r8)
			r8 = fma(K[31], r14, r5)
			r5 = fma(K[29], r14, r13)
			r13 = fma(K[15], r14, r10)
			r14 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r12 = fma(r13, W[0][2], r14)
			r14 = (r8 * W[2][1])
			r11 = fma(r13, W[1][2], r10)
			r10 = fma(r5, W[0][3], r12)
			r12 = fma(r13, W[2][2], r14)
			r14 = fma(r5, W[1][3], r11)
			r11 = (r10 + W[0][4])
			r10 = fma(r5, W[2][3], r12)
			r12 = (r14 + W[1][4])
			r14 = (r10 + W[2][4])
			r10 = (r8 * W[3][1])
			r9 = fma(r13, W[3][2], r10)
			r10 = (r11 * W[7][1])
			r6 = fma(r5, W[3][3], r9)
			r9 = fma(r12, W[7][2], r10)
			r10 = (r11 * W[6][1])
			r11 = (r6 + W[3][4])
			r6 = (r14 + 0.019999999552965164)
			r14 = fma(r12, W[6][2], r10)
			r10 = fma(r6, W[7][3], r9)
			r9 = fma(r6, W[6][3], r14)
			r14 = fma(r11, W[7][4], r10)
			r10 = (1.0 / r14)
			r14 = fma(r11, W[6][4], r9)
			r11 = (r8 * W[8][1])
			r9 = (r14 * r10)
			r14 = (r8 * W[9][1])
			r10 = fma(r13, W[8][2], r11)
			r11 = fma(r13, W[9][2], r14)
			r14 = (r8 * W[11][1])
			r8 = fma(r5, W[9][3], r11)
			r11 = fma(r13, W[11][2], r14)
			r14 = fma(r5, W[8][3], r10)
			r10 = (r8 + W[9][4])
			r8 = fma(r5, W[11][3], r11)
			r5 = (r14 + W[8][4])
			r14 = (r8 + W[11][4])
			r8 = (r9 * r14)
			r4 = r5
			r3 = r10
			r1 = r8
			r2 = r14
			if (not K[14]) then
			else
				r1 = K[11]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

