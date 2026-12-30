-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_ready__smoke_child.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			K[11] = sqrt(r7)
			r6 = sqrt(r5)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r9 = (K[11] > 0.0)
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = mn(0.0, r4)
			r4 = r5
			r12 = r8
			if r9 then
				r13 = rsq(r7)
				r7 = r13
			else
				r7 = 0
			end
			r13 = r7
			if (not r9) then
				r13 = 0
			end
			r7 = r13
			if r11 then
				r14 = rsq(r5)
				r4 = r14
			end
			r14 = (r10 > 0.0)
			r10 = (r6 + (-0.0))
			r6 = clamp(r10, 0.0, 1.0)
			if r14 then
				r10 = rsq(r8)
				r12 = r10
			end
			if r9 then
				r10 = (r13 * D[8][1])
				r8 = r10
			else
				r8 = 0
			end
			if r9 then
				r10 = (r13 * D[9][1])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r6 + r2)
			if r9 then
				r9 = (r13 * D[10][1])
				r7 = r9
			end
			if r11 then
				r9 = (r4 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			r9 = r13
			if r11 then
				r13 = (r4 * D[9][2])
				r6 = r13
			else
				r6 = 0
			end
			if r11 then
				r13 = (r4 * D[10][2])
				r4 = r13
			else
				r4 = 0
			end
			if (not r11) then
				r9 = 0
			end
			if r14 then
				r11 = (r12 * D[8][3])
				r13 = r11
			else
				r13 = 0
			end
			r11 = r13
			if r14 then
				r13 = (r12 * D[9][3])
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if r14 then
				r2 = (r12 * D[10][3])
				r12 = r2
			else
				r12 = 0
			end
			r2 = r12
			if (not r14) then
				r2 = 0
			end
			if (not r14) then
				r13 = 0
			end
			if (not r14) then
				r11 = 0
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.ScaleAttr[4]
			r12 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r17 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r20 = (r1 + D[2][4])
			r1 = (r3 + 0)
			r21 = (r20 * (-0.043943305035189187))
			r22 = exp2(r21)
			r21 = fma((-32.830826421560914), r22, 32.830826421560914)
			r22 = (0.0 - r21)
			r21 = (r20 + r22)
			r22 = (r21 * 33.33336512250753)
			r21 = (r22 * 0.00029999998514540493)
			r22 = (r21 * 0)
			r23 = (r21 * 1)
			r24 = (r21 * 0)
			r21 = (r23 * r6)
			r6 = (r23 * r5)
			r5 = (r23 * r13)
			r13 = fma(1.4499997876584561, r1, 1.2599999904632568)
			r23 = fma(r22, r9, r21)
			r21 = fma(r22, r8, r6)
			r6 = fma(1.4499997876584561, r1, 1.2599999904632568)
			r1 = fma(r22, r11, r5)
			r5 = (r20 * (-0.043943305035189187))
			r20 = exp2(r5)
			r5 = fma(r20, (-33.33336512250753), 33.33336512250753)
			r20 = fma(r24, r7, r21)
			r21 = (r3 >= 0)
			r7 = (r21 and 1.0 or 0.0)
			r21 = fma(r24, r4, r23)
			r23 = fma(r24, r2, r1)
			r2 = fma(r5, r12, r20)
			r12 = (r3 >= 0.20000000298023224)
			r20 = (r12 and 1.0 or 0.0)
			r12 = fma(r7, (-1.2599999904632568), 1.2599999904632568)
			r1 = fma(r5, r15, r21)
			r15 = fma(r7, (-1.2599999904632568), 1.2599999904632568)
			r21 = fma(r5, r16, r23)
			r16 = fma(r2, r14, r17)
			r17 = (r3 + (-0.20000000298023224))
			r2 = (0.0 - r20)
			r5 = fma(r7, r2, r7)
			r2 = (r3 >= 0.4699999988079071)
			r7 = (r2 and 1.0 or 0.0)
			r2 = fma(r1, r14, r18)
			r18 = (r3 + (-0.4699999988079071))
			r1 = (r16 * D[4][1])
			r23 = fma(r21, r14, r19)
			r19 = fma(0.92592594023431141, r17, 1.5499999523162842)
			r21 = fma(r13, r5, r12)
			r13 = (0.0 - r7)
			r12 = fma(r20, r13, r20)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = (r16 * D[5][1])
			r20 = fma(r2, D[4][2], r1)
			r1 = fma(r6, r5, r15)
			r15 = fma(0.3773585796865459, r18, 1.7999999523162842)
			r6 = fma(r19, r12, r21)
			r21 = A.ScaleAttr[2]
			r19 = (0.0 - r3)
			r5 = fma(r7, r19, r7)
			r19 = fma(0.92592594023431141, r17, 1.5499999523162842)
			r17 = fma(r2, D[5][2], r13)
			r13 = fma(r23, D[4][3], r20)
			r20 = (r16 * D[6][1])
			r16 = fma(0.3773585796865459, r18, 1.7999999523162842)
			r18 = fma(r15, r5, r6)
			r6 = fma(r19, r12, r1)
			r12 = fma(r23, D[5][3], r17)
			K[12] = (r13 + D[4][4])
			r13 = fma(r2, D[6][2], r20)
			r2 = fma(r3, 2, r18)
			r18 = fma(r16, r5, r6)
			K[10] = (r12 + D[5][4])
			r12 = (0.0 - W[17][1])
			r6 = (K[12] + r12)
			r12 = fma(r23, D[6][3], r13)
			r13 = (r10 * r2)
			r10 = fma(r3, 2, r18)
			r3 = (0.0 - W[17][2])
			r18 = (K[10] + r3)
			r3 = (r6 * r6)
			K[7] = (r12 + D[6][4])
			K[8] = (r13 * D[3][2])
			r13 = (r10 * r21)
			r10 = fma(r18, r18, r3)
			r3 = (0.0 - W[17][3])
			r18 = (K[7] + r3)
			K[13] = (r13 * D[3][3])
			r13 = fma(r18, r18, r10)
			r10 = sqrt(r13)
			r13 = mn(r10, 2)
			K[9] = (r13 * 0.5)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r5 = i2f(vid)
			r6 = K[11]
			r7 = r5
			r8 = band(f2i(r5), 1)
			r9 = (r8 ~= 0)
			r8 = band(f2i(r5), 2)
			r5 = (r8 ~= 0)
			if r9 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r9) then
				r8 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = (K[8] * r5)
			r5 = fma(0.5, 0, r6)
			r6 = (r8 * W[12][1])
			r9 = (K[13] * r5)
			r5 = (r8 * W[13][1])
			r7 = (r8 * W[14][1])
			r8 = fma(r9, W[12][2], r6)
			r6 = fma(r9, W[13][2], r5)
			r5 = fma(r9, W[14][2], r7)
			r9 = fma(0.0, W[12][3], r8)
			r8 = fma(0.0, W[13][3], r6)
			r6 = fma(0.0, W[14][3], r5)
			r5 = (r9 + W[12][4])
			r9 = (r8 + W[13][4])
			r8 = fma(K[9], r5, K[12])
			r5 = (r6 + W[14][4])
			r6 = fma(K[9], r9, K[10])
			r9 = (r8 * W[0][1])
			r7 = fma(K[9], r5, K[7])
			r5 = (r8 * W[1][1])
			r10 = (r8 * W[2][1])
			r11 = (r8 * W[9][1])
			r12 = (r8 * W[11][1])
			r13 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r5)
			r5 = fma(r6, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r14 = fma(r6, W[9][2], r11)
			r11 = fma(r7, W[0][3], r13)
			r13 = fma(r6, W[11][2], r12)
			r12 = fma(r7, W[1][3], r9)
			r9 = fma(r7, W[2][3], r5)
			r5 = fma(r6, W[3][2], r10)
			r10 = fma(r7, W[9][3], r14)
			r14 = (r11 + W[0][4])
			r11 = fma(r7, W[11][3], r13)
			r13 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = fma(r7, W[3][3], r5)
			r5 = (r10 + W[9][4])
			r10 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r11 + W[11][4])
			r11 = (r12 + 0.20000000298023224)
			r12 = (r9 + W[3][4])
			r9 = fma(r13, W[7][2], r10)
			r10 = fma(r13, W[6][2], r15)
			r13 = (r8 * W[8][1])
			r8 = fma(r11, W[7][3], r9)
			r9 = fma(r11, W[6][3], r10)
			r10 = fma(r6, W[8][2], r13)
			r13 = fma(r12, W[7][4], r8)
			r8 = fma(r12, W[6][4], r9)
			r9 = (1.0 / r13)
			r13 = fma(r7, W[8][3], r10)
			r10 = (r8 * r9)
			r8 = (r13 + W[8][4])
			r13 = (r10 * r14)
			r2 = r8
			r4 = r5
			r1 = r13
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

