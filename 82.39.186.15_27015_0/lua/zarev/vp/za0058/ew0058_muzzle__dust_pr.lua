-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_muzzle__dust_pr.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r7 > 0.0)
			r7 = sqrt(r9)
			r11 = (r5 > 0.0)
			r5 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r7 = 0
			end
			K[17] = r7
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r2 = 0
			end
			K[11] = r2
			if r13 then
				r8 = rsq(r9)
				r12 = r8
			end
			r8 = r12
			if r10 then
				r12 = (r7 * D[8][1])
				K[22] = r12
			else
				K[22] = 0
			end
			if r10 then
				r12 = (r7 * D[9][1])
				K[12] = r12
			else
				K[12] = 0
			end
			if r11 then
				r12 = (r2 * D[8][2])
				r9 = r12
			else
				r9 = 0
			end
			K[8] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r12 = r9
			else
				r12 = 0
			end
			r9 = (r5 + r4)
			K[18] = r12
			if r10 then
				r10 = (r7 * D[10][1])
				K[17] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[11] = r10
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r11) then
				K[8] = 0
			end
			if (not r13) then
				r8 = 0
			end
			K[15] = r8
			if r13 then
				r11 = (r8 * D[8][3])
				K[26] = r11
			else
				K[26] = 0
			end
			if r13 then
				r11 = (r8 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r8 * D[10][3])
				K[15] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r8 = (r6 * 2.0)
			r11 = floor(r8)
			r8 = (r3 >= 0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = fma(r10, (-1.5), 1.5)
			r2 = A.RandomAttr[3]
			r7 = fma(r10, (-1.5), 1.5)
			r12 = (r13 * 2.0)
			r4 = floor(r12)
			r12 = (r11 < 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = fma(r10, (-1.5), 1.5)
			r14 = (r11 > 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = (r3 + 0)
			r15 = (r4 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r5)
			r5 = (r15 + r11)
			r11 = fma(r14, 0, 1.5)
			r15 = fma(r14, 0, 1.5)
			r17 = fma(r14, 0, 1.5)
			r14 = (r2 * 2.0)
			r18 = (r4 > 0.0)
			r4 = (r18 and 1.0 or 0.0)
			r18 = floor(r14)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = (r6 + r13)
			r19 = (r13 + r2)
			r20 = (0.0 - r16)
			r16 = (r20 + r4)
			r20 = (r6 + r2)
			r4 = fma(r14, 0.5, (-0.5))
			r14 = fma(r19, 0.5, (-0.5))
			r19 = (0.0 - r10)
			r21 = fma(r3, r19, r10)
			r19 = (r18 < 0.0)
			r10 = (r19 and 1.0 or 0.0)
			r19 = fma(r20, 0.5, (-0.5))
			r20 = (r18 > 0.0)
			r18 = (r20 and 1.0 or 0.0)
			r20 = (r4 * 0)
			r4 = (r14 * 0)
			r14 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = (r16 * 0)
			r16 = fma(r11, r21, r8)
			r11 = (r19 * 0)
			r19 = (0.0 - r10)
			r10 = (r19 + r18)
			r19 = fma(r20, 2.0, 0)
			r20 = fma(r15, r21, r7)
			r15 = A.ScaleAttr[2]
			r7 = fma(r17, r21, r12)
			r17 = fma(r4, 2.0, 0)
			r4 = (r5 * 0)
			r5 = (r10 * 0)
			r10 = (r19 * r24)
			r12 = fma(r3, 1.5, r16)
			r16 = fma(r11, 2.0, 0)
			r11 = A.ScaleAttr[3]
			r21 = (r17 * r5)
			r18 = fma(r10, (-2.0), r19)
			r10 = fma(r3, 1.5, r20)
			r20 = A.ScaleAttr[4]
			r19 = fma(r3, 1.5, r7)
			r3 = (r9 * r12)
			r9 = (r24 * r14)
			r24 = (r5 * r22)
			r5 = (r4 * r23)
			r12 = (r16 * r4)
			r4 = (r2 + (-0.5))
			r2 = fma(r9, (-2.0), r14)
			r14 = fma(r24, (-2.0), r22)
			r24 = fma(r5, (-2.0), r23)
			r23 = (r6 + (-0.5))
			r6 = (r13 + (-0.5))
			r13 = fma(r21, (-2.0), r17)
			r17 = fma(r12, (-2.0), r16)
			r12 = fma(r4, 0, r24)
			r4 = fma(r23, 0, r2)
			r2 = fma(r6, 0, r14)
			r6 = (r1 + D[2][4])
			r14 = (r10 * r15)
			r10 = fma(r17, r1, r12)
			r17 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r23 = fma(r18, r1, r4)
			r4 = fma(r13, r1, r2)
			r2 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r18 = cos(r10)
			r24 = sin(r10)
			K[19] = (r14 * D[3][3])
			r14 = cos(r23)
			r10 = sin(r23)
			r23 = cos(r4)
			r16 = (r19 * r11)
			r11 = sin(r4)
			K[13] = (r3 * D[3][2])
			r3 = ((-0.074000599547213899) * r6)
			r4 = exp2(r3)
			r3 = fma((-19.495720694526682), r4, 19.495720694526682)
			r4 = (0.0 - r3)
			r3 = (r4 + r6)
			r4 = (r3 * 19.999995231629555)
			r3 = (r4 * 0)
			r4 = (r3 * 0)
			r19 = (r3 * (-1))
			r21 = (r3 * 0)
			r3 = ((-0.074000599547213899) * r6)
			r6 = exp2(r3)
			r3 = fma(r6, (-19.999995231629555), 19.999995231629555)
			K[24] = (r16 * D[3][4])
			K[30] = (0.0 - r24)
			K[20] = (r18 * r23)
			K[21] = (r18 * r14)
			r16 = (r10 * r11)
			r6 = (r14 * r23)
			r5 = (r10 * r23)
			r23 = (r14 * r11)
			K[28] = (r18 * r11)
			K[29] = (r18 * r10)
			r10 = fma(r3, r17, r4)
			K[27] = fma(r24, r6, r16)
			r4 = fma(r3, r12, r19)
			r19 = fma(r3, r15, r21)
			r21 = (0.0 - r5)
			K[9] = fma(r24, r23, r21)
			r21 = (0.0 - r23)
			K[10] = fma(r24, r5, r21)
			r5 = fma(r10, r20, r2)
			r10 = fma(r4, r20, r13)
			K[14] = fma(r24, r16, r6)
			r6 = (r5 * D[4][1])
			r16 = fma(r19, r20, r1)
			r20 = (r5 * D[6][1])
			r1 = (r5 * D[5][1])
			r5 = fma(r10, D[4][2], r6)
			r6 = fma(r10, D[6][2], r20)
			r20 = fma(r10, D[5][2], r1)
			r10 = fma(r16, D[4][3], r5)
			r5 = fma(r16, D[5][3], r20)
			K[25] = (r10 + D[4][4])
			r10 = fma(r16, D[6][3], r6)
			K[16] = (r5 + D[5][4])
			K[23] = (r10 + D[6][4])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r8)
			r8 = (K[13] * r6)
			r6 = (r5 * K[30])
			r9 = (K[24] * r7)
			r7 = fma(r8, K[20], r6)
			r6 = (r5 * K[21])
			r10 = fma(K[28], r9, r7)
			r7 = (r5 * K[29])
			r11 = fma(r8, K[27], r6)
			r6 = (0.0 + r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[10], r7)
			r7 = fma(K[9], r9, r11)
			r11 = (r6 * K[22])
			r12 = fma(0.0, r8, r10)
			r10 = fma(K[14], r9, r5)
			r5 = (0.0 + r7)
			r7 = (r6 * K[12])
			r8 = (0.0 + r10)
			r10 = fma(r5, K[8], r11)
			r11 = fma(0.0, r9, r12)
			r12 = (r6 * K[17])
			r6 = fma(r5, K[18], r7)
			r7 = fma(r8, K[26], r10)
			r10 = (r11 + 1.0)
			r11 = fma(r5, K[11], r12)
			r12 = fma(r8, K[7], r6)
			r6 = fma(K[25], r10, r7)
			r7 = fma(r8, K[15], r11)
			r8 = fma(K[16], r10, r12)
			r12 = (r6 * W[0][1])
			r11 = (r6 * W[1][1])
			r5 = fma(K[23], r10, r7)
			r7 = (r6 * W[2][1])
			r10 = (r6 * W[9][1])
			r9 = fma(r8, W[0][2], r12)
			r12 = fma(r8, W[1][2], r11)
			r11 = (r6 * W[3][1])
			r13 = fma(r8, W[2][2], r7)
			r7 = fma(r8, W[9][2], r10)
			r10 = fma(r5, W[0][3], r9)
			r9 = fma(r5, W[1][3], r12)
			r12 = fma(r8, W[3][2], r11)
			r11 = fma(r5, W[2][3], r13)
			r13 = fma(r5, W[9][3], r7)
			r7 = (r10 + W[0][4])
			r10 = (r9 + W[1][4])
			r9 = fma(r5, W[3][3], r12)
			r12 = (r11 + W[2][4])
			r11 = (r7 * W[7][1])
			r14 = (r7 * W[6][1])
			r7 = (r9 + W[3][4])
			r9 = (r12 + 0)
			r12 = fma(r10, W[7][2], r11)
			r11 = fma(r10, W[6][2], r14)
			r14 = (r6 * W[11][1])
			r10 = (r6 * W[8][1])
			r6 = fma(r9, W[7][3], r12)
			r12 = fma(r9, W[6][3], r11)
			r11 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[8][2], r10)
			r8 = fma(r7, W[7][4], r6)
			r6 = fma(r7, W[6][4], r12)
			r7 = (1.0 / r8)
			r8 = fma(r5, W[11][3], r11)
			r11 = fma(r5, W[8][3], r14)
			r14 = (r13 + W[9][4])
			r13 = (r8 + W[11][4])
			r8 = (r11 + W[8][4])
			r11 = (r6 * r7)
			r6 = (r11 * r13)
			r2 = r8
			r4 = r14
			r1 = r6
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

