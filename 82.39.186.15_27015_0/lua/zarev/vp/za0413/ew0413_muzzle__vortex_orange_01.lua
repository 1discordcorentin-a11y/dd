-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_muzzle__vortex_orange_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r5 > 0.0)
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[8] = r9
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r13 then
				r14 = rsq(r10)
				r5 = r14
			end
			r14 = r5
			if r11 then
				r5 = (r9 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r9 * D[9][1])
				K[11] = r5
			else
				K[11] = 0
			end
			if r12 then
				r5 = (r8 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[14] = r10
			if r12 then
				r10 = (r8 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r7 + r6)
			K[27] = r5
			if r11 then
				r11 = (r9 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[26] = r2
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r13) then
				r14 = 0
			end
			K[15] = r14
			if r13 then
				r12 = (r14 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r13 then
				r2 = (r14 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r13 then
				r2 = (r14 * D[10][3])
				K[15] = r2
			end
			if (not r13) then
				K[9] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r14 = (r4 + r13)
			r12 = (r13 + r2)
			r11 = (r4 + r2)
			r8 = fma(r14, 0.5, (-0.5))
			r14 = (r4 * 2.0)
			r9 = floor(r14)
			r14 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r9 < 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r9 > 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r6 = (r3 + (-0.23000000417232513))
			r7 = fma(r11, 3.7480866747405042, 0.46182000637054443)
			r15 = fma(r11, 3.7480866747405042, 0.46182000637054443)
			r16 = fma(r11, 3.7480866747405042, 0.46182000637054443)
			r11 = (r13 * 2.0)
			r17 = (0.0 - r5)
			r5 = (r17 + r9)
			r9 = floor(r11)
			r11 = (r2 * 2.0)
			r17 = fma(2.3732227104146584, r6, 1.3238799571990967)
			r18 = floor(r11)
			r11 = fma(2.3732227104146584, r6, 1.3238799571990967)
			r19 = fma(2.3732227104146584, r6, 1.3238799571990967)
			r6 = (r3 >= 0)
			r20 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.5899999737739563))
			r21 = (r3 >= 0.23000000417232513)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(r20, (-0.46182000637054443), 0.46182000637054443)
			r23 = (r9 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r20, (-0.46182000637054443), 0.46182000637054443)
			r25 = (r9 > 0.0)
			r9 = (r25 and 1.0 or 0.0)
			r25 = fma(r20, (-0.46182000637054443), 0.46182000637054443)
			r26 = (r18 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r8 * 0)
			r8 = (r18 > 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r22)
			r28 = fma(r20, r8, r20)
			r20 = fma(0.78478028929766686, r6, 2.1782400608062744)
			r8 = fma(0.78478028929766686, r6, 2.1782400608062744)
			r29 = fma(0.78478028929766686, r6, 2.1782400608062744)
			r6 = (r1 * (-0.036525840746621956))
			r30 = (0.0 - r27)
			r27 = (r30 + r18)
			r18 = fma(r7, r28, r21)
			r7 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = (0.0 - r24)
			r24 = (r31 + r9)
			r9 = (r3 >= 0.5899999737739563)
			r31 = (r9 and 1.0 or 0.0)
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = fma(r15, r28, r25)
			r15 = A.ScaleAttr[2]
			r25 = (r14 * 0)
			r14 = exp2(r6)
			r6 = (0.0 - r31)
			r32 = fma(r22, r6, r22)
			r22 = fma(r26, 2.0, 0)
			r26 = fma(r16, r28, r23)
			r28 = (r24 * 1)
			r24 = (0.0 - r3)
			r23 = fma(r31, r24, r31)
			r31 = (r12 * 0)
			r12 = fma(r11, r32, r9)
			r9 = (r5 * 0)
			r5 = fma(r17, r32, r18)
			r18 = fma(r19, r32, r26)
			r19 = (r22 * r28)
			r32 = fma(r25, 2.0, 0)
			r25 = fma(r8, r23, r12)
			r12 = A.ScaleAttr[4]
			r8 = fma(r31, 2.0, 0)
			r31 = (r28 * r7)
			r28 = (r9 * r30)
			r26 = (r27 * 1)
			r27 = fma(r20, r23, r5)
			r20 = fma(r14, (-40.000038147009036), 40.000038147009036)
			r14 = fma(r29, r23, r18)
			r18 = A.ScaleAttr[3]
			r23 = fma(r31, (-2.0), r7)
			r7 = (r8 * r9)
			r9 = fma(r28, (-2.0), r30)
			r30 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r26 * r21)
			r28 = fma(r19, (-2.0), r22)
			r19 = fma(r7, (-2.0), r8)
			r7 = (r1 + D[2][4])
			r1 = fma(r30, 0, r23)
			r23 = fma(r4, 0, r9)
			r9 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r8 = fma(r2, (-2.0), r21)
			r2 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r31 = (r32 * r26)
			r26 = (r13 + (-0.5))
			r13 = fma(r28, r20, r1)
			r28 = fma(r19, r20, r23)
			r19 = fma(r3, 2.5, r27)
			r27 = fma(r31, (-2.0), r32)
			r32 = fma(r26, 0.34906584024429321, r8)
			r8 = fma(r3, 2.5, r14)
			r14 = cos(r13)
			r26 = sin(r13)
			r13 = fma(r3, 2.5, r25)
			r25 = sin(r28)
			r3 = fma(r27, r20, r32)
			r20 = cos(r28)
			r28 = (r13 * r15)
			r15 = ((-0.074000599547213899) * r7)
			r13 = exp2(r15)
			r15 = fma((-19.495720694526682), r13, 19.495720694526682)
			r13 = (0.0 - r15)
			r15 = (r13 + r7)
			r13 = (r15 * 19.999995231629555)
			r15 = (r13 * 0.004999999888241291)
			r13 = (r15 * 0)
			r27 = (r15 * 0)
			r32 = (r15 * (-1))
			r15 = ((-0.074000599547213899) * r7)
			r7 = exp2(r15)
			r15 = fma(r7, (-19.999995231629555), 19.999995231629555)
			r7 = (r8 * r18)
			r18 = sin(r3)
			r8 = (r10 * r19)
			r19 = fma(r15, r2, r13)
			r2 = cos(r3)
			K[29] = (r28 * D[3][3])
			r28 = (r26 * r20)
			r3 = (r14 * r25)
			r13 = fma(r15, r21, r27)
			K[28] = (r8 * D[3][2])
			r8 = (r25 * r26)
			r21 = (r14 * r20)
			r27 = fma(r15, r22, r32)
			K[30] = (r7 * D[3][4])
			r7 = (0.0 - r3)
			K[16] = fma(r18, r28, r7)
			K[17] = fma(r18, r8, r21)
			K[12] = (r2 * r20)
			K[13] = (r2 * r25)
			K[21] = fma(r18, r21, r8)
			K[23] = (r2 * r26)
			r26 = (0.0 - r28)
			K[18] = fma(r18, r3, r26)
			r26 = fma(r19, r12, r9)
			K[20] = (r2 * r14)
			r2 = fma(r13, r12, r4)
			r4 = (r26 * D[4][1])
			K[10] = (0.0 - r18)
			r18 = (r26 * D[6][1])
			r13 = fma(r27, r12, r30)
			r30 = (r26 * D[5][1])
			r26 = fma(r2, D[4][2], r4)
			r4 = fma(r2, D[5][2], r30)
			r30 = fma(r13, D[4][3], r26)
			r26 = fma(r2, D[6][2], r18)
			r2 = fma(r13, D[5][3], r4)
			K[24] = (r30 + D[4][4])
			r30 = fma(r13, D[6][3], r26)
			K[25] = (r2 + D[5][4])
			K[19] = (r30 + D[6][4])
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
			r5 = fma(0.5, (-0.05000000074505806), r6)
			r6 = (K[29] * r5)
			r5 = (K[28] * r8)
			r8 = (K[30] * r7)
			r7 = (r6 * K[16])
			r9 = (r6 * K[17])
			r10 = fma(r5, K[12], r7)
			r7 = fma(r5, K[13], r9)
			r9 = (r6 * K[23])
			r11 = (0.0 * r6)
			r6 = fma(K[21], r8, r10)
			r10 = fma(K[18], r8, r7)
			r7 = fma(r5, K[10], r9)
			r9 = fma(0.0, r5, r11)
			r11 = (0.0 + r6)
			r6 = (0.0 + r10)
			r10 = fma(K[20], r8, r7)
			r7 = (r11 * K[22])
			r5 = fma(0.0, r8, r9)
			r8 = (r11 * K[11])
			r9 = (0.0 + r10)
			r10 = fma(r6, K[14], r7)
			r7 = (r11 * K[8])
			r11 = fma(r6, K[27], r8)
			r8 = fma(r9, K[9], r10)
			r10 = (r5 + 1.0)
			r5 = fma(r6, K[26], r7)
			r6 = fma(r9, K[7], r11)
			r11 = fma(K[24], r10, r8)
			r8 = fma(r9, K[15], r5)
			r9 = fma(K[25], r10, r6)
			r6 = (r11 * W[0][1])
			r5 = (r11 * W[1][1])
			r7 = fma(K[19], r10, r8)
			r8 = (r11 * W[2][1])
			r10 = (r11 * W[9][1])
			r12 = fma(r9, W[0][2], r6)
			r6 = fma(r9, W[1][2], r5)
			r5 = (r11 * W[3][1])
			r13 = fma(r9, W[2][2], r8)
			r8 = fma(r9, W[9][2], r10)
			r10 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r6)
			r6 = fma(r9, W[3][2], r5)
			r5 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[9][3], r8)
			r8 = (r10 + W[0][4])
			r10 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = fma(r7, W[3][3], r6)
			r6 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r12 + 0.10000000149011612)
			r12 = (r5 + W[3][4])
			r5 = fma(r10, W[7][2], r6)
			r6 = fma(r10, W[6][2], r14)
			r10 = (r11 * W[8][1])
			r14 = fma(r8, W[7][3], r5)
			r5 = (r11 * W[11][1])
			r11 = fma(r8, W[6][3], r6)
			r6 = fma(r9, W[8][2], r10)
			r10 = fma(r12, W[7][4], r14)
			r14 = fma(r9, W[11][2], r5)
			r9 = (1.0 / r10)
			r10 = fma(r12, W[6][4], r11)
			r11 = fma(r7, W[8][3], r6)
			r6 = (r13 + W[9][4])
			r13 = fma(r7, W[11][3], r14)
			r14 = (r11 + W[8][4])
			r11 = (r13 + W[11][4])
			r13 = (r10 * r9)
			r10 = (r13 * r11)
			r4 = r14
			r3 = r6
			r1 = r10
			r2 = r11
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

