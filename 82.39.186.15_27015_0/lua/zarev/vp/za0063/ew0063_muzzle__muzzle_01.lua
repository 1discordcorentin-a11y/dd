-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__muzzle_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r7 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r12 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r9
			if r10 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[27] = r15
			if r10 then
				r15 = (r12 * D[9][1])
				K[8] = r15
			else
				K[8] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r11 then
				r14 = (r8 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[22] = r15
			if r10 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r6)
			if r11 then
				r5 = (r8 * D[10][2])
				r2 = r5
			end
			K[26] = r2
			if (not r10) then
				K[27] = 0
			end
			if (not r11) then
				K[26] = 0
			end
			if (not r11) then
				K[22] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r7 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[19] = r11
			if r7 then
				r11 = (r9 * D[10][3])
				r13 = r11
			end
			K[14] = r13
			if (not r7) then
				K[14] = 0
			end
			if (not r7) then
				K[19] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[2]
			r13 = (r4 * 2.0)
			r11 = floor(r13)
			r13 = (r3 >= 0.17000000178813934)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (r7 * 2.0)
			r10 = floor(r13)
			r13 = A.RandomAttr[3]
			r2 = (r11 < 0.0)
			r5 = (r2 and 1.0 or 0.0)
			r2 = (r11 > 0.0)
			r11 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r8 = (0.0 - r5)
			r5 = (r8 + r11)
			r8 = (r3 + (-0.17000000178813934))
			r11 = (r13 * 2.0)
			r6 = fma(r2, 1.2032354452690437, 1)
			r12 = floor(r11)
			r11 = fma(r2, 1.2032354452690437, 1)
			r14 = fma(r2, 1.2032354452690437, 1)
			r2 = (r3 + (-0.40000000596046448))
			r16 = fma(0.61260875336952492, r8, 1.20455002784729)
			r17 = fma(0.61260875336952492, r8, 1.20455002784729)
			r18 = fma(0.61260875336952492, r8, 1.20455002784729)
			r8 = (r10 < 0.0)
			r19 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, 0.25758326309505369, 1.3454500436782837)
			r20 = (r10 > 0.0)
			r10 = (r20 and 1.0 or 0.0)
			r20 = (r3 >= 0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r2, 0.25758326309505369, 1.3454500436782837)
			r22 = fma(r2, 0.25758326309505369, 1.3454500436782837)
			r2 = (0.0 - r19)
			r19 = (r2 + r10)
			r10 = fma(r21, (-1), 1)
			r2 = (r12 < 0.0)
			r23 = (r2 and 1.0 or 0.0)
			r2 = (r12 > 0.0)
			r12 = (r2 and 1.0 or 0.0)
			r2 = fma(r21, (-1), 1)
			r24 = (0.0 - r9)
			r25 = fma(r21, r24, r21)
			r24 = (r4 + r13)
			r26 = fma(r21, (-1), 1)
			r21 = (0.0 - r23)
			r23 = (r21 + r12)
			r21 = (r4 + r7)
			r12 = (r7 + r13)
			r27 = fma(r6, r25, r10)
			r6 = (r3 >= 0.40000000596046448)
			r10 = (r6 and 1.0 or 0.0)
			r6 = fma(r24, 0.5, (-0.5))
			r24 = fma(r21, 0.5, (-0.5))
			r21 = fma(r12, 0.5, (-0.5))
			r12 = (r19 * 0)
			r19 = (0.0 - r10)
			r28 = fma(r9, r19, r9)
			r9 = (r24 * 0)
			r24 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r11, r25, r2)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = (r6 * 0)
			r6 = (r23 * 0)
			r23 = (r21 * 0)
			r21 = fma(r9, 2.0, 0)
			r9 = fma(r14, r25, r26)
			r25 = (r5 * 0)
			r5 = (0.0 - r3)
			r14 = fma(r10, r5, r10)
			r5 = fma(r17, r28, r30)
			r17 = fma(r23, 2.0, 0)
			r23 = fma(r18, r28, r9)
			r9 = (r21 * r12)
			r18 = fma(r2, 2.0, 0)
			r2 = fma(r16, r28, r27)
			r16 = fma(r8, r14, r5)
			r8 = fma(r22, r14, r23)
			r22 = (r13 + (-0.5))
			r13 = fma(r20, r14, r2)
			r20 = A.ScaleAttr[4]
			r2 = (r12 * r24)
			r12 = (r6 * r19)
			r14 = (r25 * r29)
			r23 = fma(r9, (-2.0), r21)
			r21 = (r17 * r6)
			r6 = (r18 * r25)
			r25 = fma(r2, (-2.0), r24)
			r24 = A.ScaleAttr[2]
			r2 = fma(r12, (-2.0), r19)
			r12 = fma(r14, (-2.0), r29)
			r14 = (r4 + (-0.5))
			r4 = (r7 + (-0.5))
			r7 = fma(r21, (-2.0), r17)
			r21 = fma(r6, (-2.0), r18)
			r6 = fma(r14, 0, r25)
			r25 = fma(r22, 0, r12)
			r22 = A.ScaleAttr[3]
			r12 = fma(r4, 0, r2)
			r2 = fma(r3, 1.5, r13)
			r13 = fma(r3, 1.5, r16)
			r16 = (r1 + D[2][4])
			r4 = fma(r3, 1.5, r8)
			r3 = fma(r23, r1, r6)
			r23 = fma(r21, r1, r25)
			r21 = fma(r7, r1, r12)
			r12 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r25 = (r15 * r2)
			r2 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r8 = (r13 * r24)
			r13 = sin(r23)
			r24 = cos(r23)
			r23 = cos(r3)
			K[29] = (r8 * D[3][3])
			r8 = sin(r3)
			r3 = cos(r21)
			K[24] = (r25 * D[3][2])
			r25 = sin(r21)
			r21 = (r4 * r22)
			r4 = (r16 * (-0.074000599547213899))
			r22 = exp2(r4)
			r4 = fma((-19.495720694526682), r22, 19.495720694526682)
			r22 = (0.0 - r4)
			r4 = (r16 + r22)
			r22 = (r4 * 19.999995231629555)
			r4 = (r22 * 0)
			r22 = (r4 * 0)
			r14 = (r4 * (-1))
			r18 = (r4 * 0)
			r4 = (r16 * (-0.074000599547213899))
			r16 = exp2(r4)
			r4 = fma(r16, (-19.999995231629555), 19.999995231629555)
			r16 = fma(r4, r12, r22)
			K[11] = (r21 * D[3][4])
			K[12] = (0.0 - r13)
			K[9] = (r24 * r3)
			K[10] = (r24 * r23)
			r21 = (r8 * r25)
			r22 = (r23 * r3)
			r12 = (r23 * r25)
			r23 = (r8 * r3)
			K[13] = (r24 * r25)
			K[15] = fma(r13, r22, r21)
			K[21] = (r24 * r8)
			r24 = fma(r4, r7, r14)
			r14 = fma(r4, r1, r18)
			r18 = (0.0 - r23)
			K[17] = fma(r13, r12, r18)
			r18 = fma(r16, r20, r2)
			r2 = (0.0 - r12)
			K[30] = fma(r13, r23, r2)
			r23 = fma(r24, r20, r15)
			K[28] = fma(r13, r21, r22)
			r22 = (r18 * D[4][1])
			r21 = (r18 * D[6][1])
			r13 = (r18 * D[5][1])
			r18 = fma(r14, r20, r6)
			r6 = fma(r23, D[4][2], r22)
			r22 = fma(r23, D[5][2], r13)
			r13 = fma(r18, D[4][3], r6)
			r6 = fma(r18, D[5][3], r22)
			r22 = fma(r23, D[6][2], r21)
			K[18] = (r13 + D[4][4])
			K[16] = (r6 + D[5][4])
			r6 = fma(r18, D[6][3], r22)
			K[7] = (r6 + D[6][4])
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r8)
			r8 = (K[24] * r6)
			r6 = (r5 * K[12])
			r9 = fma(r8, K[9], r6)
			r6 = (K[11] * r7)
			r7 = (r5 * K[10])
			r10 = fma(r8, K[15], r7)
			r7 = fma(K[13], r6, r9)
			r9 = (r5 * K[21])
			r11 = (0.0 * r5)
			r5 = fma(K[17], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(r8, K[30], r9)
			r9 = (0.0 + r5)
			r5 = (r10 * K[27])
			r12 = fma(0.0, r8, r11)
			r8 = fma(r6, K[28], r7)
			r7 = (r10 * K[8])
			r11 = fma(r9, K[23], r5)
			r5 = fma(0.0, r6, r12)
			r6 = (0.0 + r8)
			r8 = (r10 * K[25])
			r10 = fma(r9, K[22], r7)
			r7 = fma(r6, K[20], r11)
			r11 = (r5 + 1.0)
			r5 = fma(r9, K[26], r8)
			r9 = fma(r6, K[19], r10)
			r10 = fma(K[18], r11, r7)
			r7 = fma(r6, K[14], r5)
			r6 = fma(K[16], r11, r9)
			r9 = (r10 * W[0][1])
			r5 = (r10 * W[1][1])
			r8 = (r10 * W[2][1])
			r12 = fma(K[7], r11, r7)
			r11 = (r10 * W[8][1])
			r7 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r5)
			r5 = fma(r6, W[2][2], r8)
			r8 = (r10 * W[3][1])
			r13 = fma(r6, W[8][2], r11)
			r11 = fma(r12, W[0][3], r7)
			r7 = fma(r12, W[1][3], r9)
			r9 = fma(r12, W[2][3], r5)
			r5 = fma(r6, W[3][2], r8)
			r8 = (r10 * W[11][1])
			r14 = fma(r12, W[8][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r7 + W[1][4])
			r7 = (r9 + W[2][4])
			r9 = fma(r12, W[3][3], r5)
			r5 = (r14 + W[8][4])
			r14 = (r13 * W[7][1])
			r2 = r5
			r5 = (r7 + 0)
			r7 = (r13 * W[6][1])
			r13 = (r9 + W[3][4])
			r9 = fma(r11, W[7][2], r14)
			r14 = fma(r11, W[6][2], r7)
			r7 = (r10 * W[9][1])
			r10 = fma(r5, W[7][3], r9)
			r9 = fma(r5, W[6][3], r14)
			r14 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[9][2], r7)
			r7 = fma(r13, W[7][4], r10)
			r10 = (1.0 / r7)
			r7 = fma(r13, W[6][4], r9)
			r13 = fma(r12, W[11][3], r14)
			r14 = fma(r12, W[9][3], r8)
			r8 = (r13 + W[11][4])
			r13 = (r14 + W[9][4])
			r3 = r8
			r14 = (r7 * r10)
			r4 = r13
			r13 = (r14 * r8)
			r1 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

